[CmdletBinding()]
param(
    [string]$CacheRoot,
    [string]$LockFile,
    [switch]$PassThru
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

function New-ClaatException {
    param([string]$Message, [int]$ExitCode, [System.Exception]$InnerException)
    if ($InnerException) {
        $exception = New-Object System.Exception($Message, $InnerException)
    } else {
        $exception = New-Object System.Exception($Message)
    }
    $exception.Data['ExitCode'] = $ExitCode
    return $exception
}

function Assert-PathInsideRoot {
    param([string]$Path, [string]$Root, [int]$ExitCode = 10)
    $fullRoot = [System.IO.Path]::GetFullPath($Root).TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    $fullPath = [System.IO.Path]::GetFullPath($Path)
    if (-not $fullPath.StartsWith($fullRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw (New-ClaatException "Path escapes the approved root: $fullPath" $ExitCode $null)
    }
    return $fullPath
}

function Assert-NoReparsePoint {
    param([string]$Path, [string]$StopAt, [int]$ExitCode = 10)
    $cursor = [System.IO.Path]::GetFullPath($Path)
    $stop = [System.IO.Path]::GetFullPath($StopAt).TrimEnd('\', '/')
    while ($cursor.Length -ge $stop.Length -and (Test-Path -LiteralPath $cursor)) {
        $item = Get-Item -LiteralPath $cursor -Force
        if (($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
            throw (New-ClaatException "Reparse points are not allowed in the tool cache: $cursor" $ExitCode $null)
        }
        if ($cursor -eq $stop) { break }
        $parent = Split-Path -Parent $cursor
        if (-not $parent -or $parent -eq $cursor) { break }
        $cursor = $parent
    }
}

function Read-ClaatLock {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$LockFile)

    try {
        $resolved = (Resolve-Path -LiteralPath $LockFile).Path
        $lock = Get-Content -Raw -LiteralPath $resolved | ConvertFrom-Json
    } catch {
        throw (New-ClaatException "Cannot read CLaaT lock file: $LockFile" 10 $_.Exception)
    }

    $required = @('name','releaseTag','platform','assetName','downloadUrl','sizeBytes','sha256','reportedVersion')
    foreach ($field in $required) {
        if (-not ($lock.PSObject.Properties.Name -contains $field) -or [string]::IsNullOrWhiteSpace([string]$lock.$field)) {
            throw (New-ClaatException "CLaaT lock field is missing: $field" 10 $null)
        }
    }

    $uri = $null
    if (-not [System.Uri]::TryCreate([string]$lock.downloadUrl, [System.UriKind]::Absolute, [ref]$uri) -or
        $uri.Scheme -ne 'https' -or $uri.Host -ne 'github.com') {
        throw (New-ClaatException 'CLaaT download URL must use HTTPS on github.com.' 10 $null)
    }
    $expectedPath = "/googlecodelabs/tools/releases/download/$($lock.releaseTag)/$($lock.assetName)"
    if ($uri.AbsolutePath -ne $expectedPath -or $uri.Query -or $uri.Fragment) {
        throw (New-ClaatException 'CLaaT download URL does not match the pinned release and asset.' 10 $null)
    }
    if ([string]$lock.name -ne 'claat' -or [string]$lock.platform -ne 'windows-amd64' -or
        [string]$lock.assetName -ne 'claat-windows-amd64.exe' -or
        [string]$lock.releaseTag -notmatch '^v[0-9]+\.[0-9]+\.[0-9]+$' -or
        [string]$lock.sha256 -notmatch '^[0-9a-fA-F]{64}$' -or [long]$lock.sizeBytes -le 0) {
        throw (New-ClaatException 'CLaaT lock values are invalid.' 10 $null)
    }
    $lock.sha256 = ([string]$lock.sha256).ToLowerInvariant()
    $lock.sizeBytes = [long]$lock.sizeBytes
    return $lock
}

function Assert-WindowsAmd64 {
    if (-not [System.Environment]::Is64BitOperatingSystem -or $env:PROCESSOR_ARCHITECTURE -notmatch '^(AMD64|x86)$') {
        throw (New-ClaatException 'This project supports CLaaT on Windows x64 only.' 11 $null)
    }
}

function Test-ClaatIntegrity {
    param([string]$Path, $Lock)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $file = Get-Item -LiteralPath $Path
    if ($file.Length -ne [long]$Lock.sizeBytes) { return $false }
    $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $Path).Hash.ToLowerInvariant()
    return $hash -eq [string]$Lock.sha256
}

function Get-VerifiedClaat {
    [CmdletBinding()]
    param([string]$CacheRoot, [string]$LockFile)

    $repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
    if (-not $LockFile) { $LockFile = Join-Path $repoRoot 'config\claat.lock.json' }
    if (-not $CacheRoot) { $CacheRoot = Join-Path $repoRoot '.tools\claat' }
    $lock = Read-ClaatLock -LockFile $LockFile
    Assert-WindowsAmd64

    $root = [System.IO.Path]::GetFullPath($CacheRoot)
    $target = Join-Path $root "$($lock.releaseTag)\$($lock.platform)\claat.exe"
    $target = Assert-PathInsideRoot -Path $target -Root $root -ExitCode 10
    if (Test-Path -LiteralPath $root) { Assert-NoReparsePoint -Path $target -StopAt $root -ExitCode 10 }
    if (Test-ClaatIntegrity -Path $target -Lock $lock) { return $target }

    $targetDirectory = Split-Path -Parent $target
    try {
        New-Item -ItemType Directory -Force -Path $targetDirectory | Out-Null
        Assert-NoReparsePoint -Path $targetDirectory -StopAt $root -ExitCode 10
    } catch {
        if ($_.Exception.Data['ExitCode']) { throw }
        throw (New-ClaatException 'Cannot create the CLaaT cache directory.' 14 $_.Exception)
    }

    $downloadLock = Join-Path $targetDirectory '.download.lock'
    $lockStream = $null
    $deadline = [DateTime]::UtcNow.AddSeconds(120)
    while (-not $lockStream) {
        try {
            $lockStream = New-Object System.IO.FileStream($downloadLock, [System.IO.FileMode]::CreateNew, [System.IO.FileAccess]::Write, [System.IO.FileShare]::None)
        } catch [System.IO.IOException] {
            if (Test-ClaatIntegrity -Path $target -Lock $lock) { return $target }
            if ([DateTime]::UtcNow -ge $deadline) {
                throw (New-ClaatException 'Timed out waiting for another CLaaT download.' 12 $_.Exception)
            }
            Start-Sleep -Milliseconds 200
        }
    }

    $part = Join-Path $targetDirectory ("claat.{0}.part" -f [Guid]::NewGuid().ToString('N'))
    try {
        if (Test-ClaatIntegrity -Path $target -Lock $lock) { return $target }
        try {
            Invoke-WebRequest -Uri ([string]$lock.downloadUrl) -OutFile $part
        } catch {
            throw (New-ClaatException 'CLaaT download failed. Check the network and retry.' 12 $_.Exception)
        }
        if (-not (Test-ClaatIntegrity -Path $part -Lock $lock)) {
            throw (New-ClaatException 'Downloaded CLaaT failed size or SHA-256 verification.' 13 $null)
        }
        try {
            if (Test-Path -LiteralPath $target) { Remove-Item -LiteralPath $target -Force }
            Move-Item -LiteralPath $part -Destination $target
        } catch {
            throw (New-ClaatException 'Verified CLaaT could not be published to the cache.' 14 $_.Exception)
        }
        if (-not (Test-ClaatIntegrity -Path $target -Lock $lock)) {
            throw (New-ClaatException 'Published CLaaT failed its final integrity check.' 13 $null)
        }
        return [System.IO.Path]::GetFullPath($target)
    } finally {
        if ($part -and (Test-Path -LiteralPath $part)) { Remove-Item -LiteralPath $part -Force -ErrorAction SilentlyContinue }
        if ($lockStream) { $lockStream.Dispose() }
        if (Test-Path -LiteralPath $downloadLock) { Remove-Item -LiteralPath $downloadLock -Force -ErrorAction SilentlyContinue }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    try {
        $path = Get-VerifiedClaat -CacheRoot $CacheRoot -LockFile $LockFile
        if ($PassThru) { Write-Output $path } else { Write-Host "CLaaT 준비 완료: $path" }
        exit 0
    } catch {
        [Console]::Error.WriteLine($_.Exception.Message)
        $code = $_.Exception.Data['ExitCode']
        if (-not $code) { $code = 14 }
        exit [int]$code
    }
}
