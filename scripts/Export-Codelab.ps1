[CmdletBinding()]
param(
    [string]$Source,
    [string]$RequestId,
    [string]$OutputRoot,
    [string]$CacheRoot,
    [string]$LockFile,
    [switch]$PassThru
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'
$exportParameters = @{
    Source = $Source
    RequestId = $RequestId
    OutputRoot = $OutputRoot
    CacheRoot = $CacheRoot
    LockFile = $LockFile
    PassThru = $PassThru
}
. (Join-Path $PSScriptRoot 'Ensure-Claat.ps1')
$Source = $exportParameters.Source
$RequestId = $exportParameters.RequestId
$OutputRoot = $exportParameters.OutputRoot
$CacheRoot = $exportParameters.CacheRoot
$LockFile = $exportParameters.LockFile
$PassThru = $exportParameters.PassThru

function New-ExportException {
    param([string]$Message, [int]$ExitCode, [System.Exception]$InnerException)
    if ($InnerException) { $exception = New-Object System.Exception($Message, $InnerException) }
    else { $exception = New-Object System.Exception($Message) }
    $exception.Data['ExitCode'] = $ExitCode
    return $exception
}

function Assert-SafeIdentifier {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Value, [string]$Name = 'identifier')
    if ($Value -notmatch '^[a-z0-9](?:[a-z0-9-]{0,62}[a-z0-9])?$') {
        throw (New-ExportException "$Name must contain only lowercase letters, numbers, and internal hyphens." 20 $null)
    }
    return $Value
}

function Assert-ExportPathInsideRoot {
    param([string]$Path, [string]$Root, [int]$ExitCode = 20)
    $fullRoot = [System.IO.Path]::GetFullPath($Root).TrimEnd('\', '/') + [System.IO.Path]::DirectorySeparatorChar
    $fullPath = [System.IO.Path]::GetFullPath($Path)
    if (-not $fullPath.StartsWith($fullRoot, [System.StringComparison]::OrdinalIgnoreCase)) {
        throw (New-ExportException "Path escapes the approved root: $fullPath" $ExitCode $null)
    }
    return $fullPath
}

function Test-CodelabMarkdown {
    [CmdletBinding()]
    param([Parameter(Mandatory = $true)][string]$Source)

    try { $path = (Resolve-Path -LiteralPath $Source).Path }
    catch { throw (New-ExportException "Markdown source was not found: $Source" 20 $_.Exception) }
    if ([System.IO.Path]::GetExtension($path) -ne '.md') {
        throw (New-ExportException 'Codelab source must be a Markdown (.md) file.' 20 $null)
    }
    $file = Get-Item -LiteralPath $path
    if ($file.Length -gt 1MB) { throw (New-ExportException 'Codelab source must be 1 MB or smaller.' 20 $null) }
    if (($file.Attributes -band [System.IO.FileAttributes]::ReparsePoint) -ne 0) {
        throw (New-ExportException 'Codelab source cannot be a reparse point.' 20 $null)
    }
    try { $content = Get-Content -Raw -Encoding UTF8 -LiteralPath $path }
    catch { throw (New-ExportException 'Codelab source could not be read.' 20 $_.Exception) }
    if ($content.IndexOf([char]0) -ge 0) { throw (New-ExportException 'Codelab source contains invalid binary data.' 20 $null) }
    if ($content -match '(?im)(\$\{[^}]+\}|<TBD>|\bTODO\b|YOUR[_ -](?:VALUE|NAME|ID))') {
        throw (New-ExportException 'Codelab source contains an unresolved placeholder.' 20 $null)
    }

    $h1 = @([regex]::Matches($content, '(?m)^# ([^#\r\n].+?)\s*$'))
    if ($h1.Count -ne 1) { throw (New-ExportException 'Codelab source must contain exactly one level-one title.' 20 $null) }
    $prefix = $content.Substring(0, $h1[0].Index)
    $metadata = @{}
    foreach ($match in [regex]::Matches($prefix, '(?m)^([a-zA-Z]+):\s*(.+?)\s*$')) {
        $metadata[$match.Groups[1].Value.ToLowerInvariant()] = $match.Groups[2].Value.Trim()
    }
    foreach ($field in @('author','summary','id','categories','environments','status')) {
        if (-not $metadata.ContainsKey($field) -or [string]::IsNullOrWhiteSpace($metadata[$field])) {
            throw (New-ExportException "Required CLaaT metadata is missing: $field" 20 $null)
        }
    }
    Assert-SafeIdentifier -Value $metadata['id'] -Name 'Codelab id' | Out-Null

    $stepMatches = @([regex]::Matches($content, '(?m)^## ([^#\r\n].+?)\s*\r?\nDuration:\s*([0-9]+:[0-5][0-9]:[0-5][0-9])\s*$'))
    $allStepHeadings = @([regex]::Matches($content, '(?m)^## ([^#\r\n].+?)\s*$'))
    if ($stepMatches.Count -lt 1 -or $stepMatches.Count -ne $allStepHeadings.Count) {
        throw (New-ExportException 'Every learner step needs a level-two heading followed by Duration: h:mm:ss.' 20 $null)
    }
    $steps = @()
    foreach ($match in $stepMatches) { $steps += $match.Groups[1].Value.Trim() }
    return [pscustomobject]@{
        Id = $metadata['id']
        Title = $h1[0].Groups[1].Value.Trim()
        Steps = $steps
        SourcePath = [System.IO.Path]::GetFullPath($path)
        SourceHash = (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash.ToLowerInvariant()
    }
}

function Assert-GeneratedCodelab {
    param([string]$Directory, $Model)
    $index = Join-Path $Directory 'index.html'
    $manifest = Join-Path $Directory 'codelab.json'
    if (-not (Test-Path -LiteralPath $index -PathType Leaf) -or -not (Test-Path -LiteralPath $manifest -PathType Leaf)) {
        throw (New-ExportException 'CLaaT staging output is missing index.html or codelab.json.' 23 $null)
    }
    $html = Get-Content -Raw -Encoding UTF8 -LiteralPath $index
    if ($html -match '(?im)(\$\{[^}]+\}|<TBD>|\bTODO\b|YOUR[_ -](?:VALUE|NAME|ID))') {
        throw (New-ExportException 'Generated HTML contains an unresolved placeholder.' 23 $null)
    }
    if ($html -notlike "*$($Model.Title)*") { throw (New-ExportException 'Generated HTML does not contain the approved title.' 23 $null) }
    foreach ($step in $Model.Steps) {
        if ($html -notlike "*$step*") { throw (New-ExportException "Generated HTML is missing an approved step: $step" 23 $null) }
    }
    foreach ($match in [regex]::Matches($html, '(?:src|href)=["'']([^"''#?]+)["'']', 'IgnoreCase')) {
        $reference = $match.Groups[1].Value
        if ($reference -match '^(?:https?:|data:|mailto:|javascript:|/)') { continue }
        $asset = Join-Path $Directory ($reference -replace '/', '\')
        if (-not (Test-Path -LiteralPath $asset)) {
            throw (New-ExportException "Generated HTML references a missing local asset: $reference" 23 $null)
        }
    }
    return $index
}

function Invoke-CodelabExport {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory = $true)][string]$Source,
        [Parameter(Mandatory = $true)][string]$RequestId,
        [string]$OutputRoot,
        [string]$CacheRoot,
        [string]$LockFile
    )
    Assert-SafeIdentifier -Value $RequestId -Name 'RequestId' | Out-Null
    $model = Test-CodelabMarkdown -Source $Source
    $repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..'))
    Assert-ExportPathInsideRoot -Path $model.SourcePath -Root $repoRoot -ExitCode 20 | Out-Null
    if (-not $OutputRoot) { $OutputRoot = Join-Path $repoRoot 'dist\codelabs' }
    $outputRootFull = [System.IO.Path]::GetFullPath($OutputRoot)
    $destination = Assert-ExportPathInsideRoot -Path (Join-Path $outputRootFull "$RequestId\$($model.Id)") -Root $outputRootFull -ExitCode 20
    $workRoot = Join-Path $repoRoot '.work\codelabs'
    $stagingRoot = Join-Path $workRoot ("{0}\export-{1}" -f $RequestId, [Guid]::NewGuid().ToString('N'))
    $stagingRoot = Assert-ExportPathInsideRoot -Path $stagingRoot -Root $workRoot -ExitCode 20

    try { $claat = Get-VerifiedClaat -CacheRoot $CacheRoot -LockFile $LockFile }
    catch {
        $code = $_.Exception.Data['ExitCode']
        if ($code) { throw }
        throw (New-ExportException 'Verified CLaaT could not be prepared.' 21 $_.Exception)
    }
    try { New-Item -ItemType Directory -Force -Path $stagingRoot | Out-Null }
    catch { throw (New-ExportException 'Cannot create the export staging directory.' 24 $_.Exception) }

    try {
        $arguments = @('export', '-f', 'html', '-o', $stagingRoot, $model.SourcePath)
        # Windows PowerShell 5.1 turns any native stderr line into a terminating
        # NativeCommandError when the caller uses Stop. CLaaT writes its normal
        # "ok" status to stderr, so collect it while trusting the process code.
        $previousErrorAction = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $toolOutput = & $claat @arguments 2>&1
            $toolExitCode = $LASTEXITCODE
        } finally {
            $ErrorActionPreference = $previousErrorAction
        }
        if ($toolExitCode -ne 0) {
            $details = ($toolOutput | Out-String).Trim()
            throw (New-ExportException "CLaaT export failed with exit code $toolExitCode. $details" 22 $null)
        }
        $generated = Join-Path $stagingRoot $model.Id
        Assert-GeneratedCodelab -Directory $generated -Model $model | Out-Null

        $parent = Split-Path -Parent $destination
        New-Item -ItemType Directory -Force -Path $parent | Out-Null
        $backup = $null
        try {
            if (Test-Path -LiteralPath $destination) {
                $backup = "$destination.backup-$([Guid]::NewGuid().ToString('N'))"
                Move-Item -LiteralPath $destination -Destination $backup
            }
            Move-Item -LiteralPath $generated -Destination $destination
            if ($backup -and (Test-Path -LiteralPath $backup)) { Remove-Item -LiteralPath $backup -Recurse -Force }
        } catch {
            if ((-not (Test-Path -LiteralPath $destination)) -and $backup -and (Test-Path -LiteralPath $backup)) {
                Move-Item -LiteralPath $backup -Destination $destination -ErrorAction SilentlyContinue
            }
            throw (New-ExportException 'Could not publish the generated Codelab; prior output was preserved.' 24 $_.Exception)
        }
        return [System.IO.Path]::GetFullPath((Join-Path $destination 'index.html'))
    } finally {
        if (Test-Path -LiteralPath $stagingRoot) { Remove-Item -LiteralPath $stagingRoot -Recurse -Force -ErrorAction SilentlyContinue }
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    try {
        $indexPath = Invoke-CodelabExport -Source $Source -RequestId $RequestId -OutputRoot $OutputRoot -CacheRoot $CacheRoot -LockFile $LockFile
        if ($PassThru) { Write-Output $indexPath } else { Write-Host "Codelab 생성 완료: $indexPath" }
        exit 0
    } catch {
        [Console]::Error.WriteLine($_.Exception.Message)
        $code = $_.Exception.Data['ExitCode']
        if (-not $code) { $code = 24 }
        exit [int]$code
    }
}
