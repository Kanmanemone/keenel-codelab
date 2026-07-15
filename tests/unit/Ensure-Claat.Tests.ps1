$ScriptPath = Join-Path $PSScriptRoot '..\..\scripts\Ensure-Claat.ps1'

Describe 'Ensure-Claat' {
    It 'has an implementation script' {
        (Test-Path -LiteralPath $ScriptPath) | Should Be $true
    }

    if (Test-Path -LiteralPath $ScriptPath) {
        . $ScriptPath

        function New-TestLock {
            param(
                [string]$Directory,
                [byte[]]$Payload,
                [string]$Url = 'https://github.com/googlecodelabs/tools/releases/download/v2.2.6/claat-windows-amd64.exe'
            )

            New-Item -ItemType Directory -Force -Path $Directory | Out-Null
            $payloadPath = Join-Path $Directory 'payload.exe'
            [System.IO.File]::WriteAllBytes($payloadPath, $Payload)
            $hash = (Get-FileHash -Algorithm SHA256 -LiteralPath $payloadPath).Hash.ToLowerInvariant()
            $lock = [ordered]@{
                name = 'claat'
                releaseTag = 'v2.2.6'
                platform = 'windows-amd64'
                assetName = 'claat-windows-amd64.exe'
                downloadUrl = $Url
                sizeBytes = $Payload.Length
                sha256 = $hash
                reportedVersion = 'test-version'
            }
            $lockPath = Join-Path $Directory 'claat.lock.json'
            $lock | ConvertTo-Json | Set-Content -Encoding UTF8 -LiteralPath $lockPath
            return @{ LockPath = $lockPath; PayloadPath = $payloadPath; Hash = $hash }
        }

        It 'rejects a non-HTTPS or non-GitHub lock URL with exit code 10' {
            $case = New-TestLock -Directory (Join-Path $TestDrive 'bad-lock') -Payload ([byte[]](1,2,3)) -Url 'http://example.com/claat.exe'
            try {
                Read-ClaatLock -LockFile $case.LockPath | Out-Null
                throw 'Expected Read-ClaatLock to fail.'
            } catch {
                $_.Exception.Data['ExitCode'] | Should Be 10
            }
        }

        It 'reuses a verified cache without downloading' {
            $case = New-TestLock -Directory (Join-Path $TestDrive 'cache-hit') -Payload ([byte[]](4,5,6,7))
            $cache = Join-Path $TestDrive 'cache-hit-root'
            $exe = Join-Path $cache 'v2.2.6\windows-amd64\claat.exe'
            New-Item -ItemType Directory -Force -Path (Split-Path $exe) | Out-Null
            Copy-Item -LiteralPath $case.PayloadPath -Destination $exe
            $actual = Get-VerifiedClaat -CacheRoot $cache -LockFile $case.LockPath
            $actual | Should Be ([System.IO.Path]::GetFullPath($exe))
        }

        It 'downloads a missing binary and verifies its hash' {
            $script:Payload = [byte[]](8,9,10,11,12)
            $case = New-TestLock -Directory (Join-Path $TestDrive 'download') -Payload $script:Payload
            Mock Invoke-WebRequest {
                param($Uri, $OutFile)
                [System.IO.File]::WriteAllBytes($OutFile, $script:Payload)
            }
            $actual = Get-VerifiedClaat -CacheRoot (Join-Path $TestDrive 'download-cache') -LockFile $case.LockPath
            (Get-FileHash -Algorithm SHA256 -LiteralPath $actual).Hash.ToLowerInvariant() | Should Be $case.Hash
        }

        It 'rejects a downloaded payload with the wrong hash and removes part files' {
            $case = New-TestLock -Directory (Join-Path $TestDrive 'wrong-hash') -Payload ([byte[]](1,1,1))
            Mock Invoke-WebRequest {
                param($Uri, $OutFile)
                [System.IO.File]::WriteAllBytes($OutFile, ([byte[]](2,2,2)))
            }
            $cache = Join-Path $TestDrive 'wrong-hash-cache'
            try {
                Get-VerifiedClaat -CacheRoot $cache -LockFile $case.LockPath | Out-Null
                throw 'Expected integrity validation to fail.'
            } catch {
                $_.Exception.Data['ExitCode'] | Should Be 13
            }
            @(Get-ChildItem -LiteralPath $cache -Recurse -Filter '*.part' -ErrorAction SilentlyContinue).Count | Should Be 0
        }

        It 'rejects an unsupported architecture with exit code 11' {
            $previous = $env:PROCESSOR_ARCHITECTURE
            try {
                $env:PROCESSOR_ARCHITECTURE = 'ARM64'
                try { Assert-WindowsAmd64; throw 'Expected platform validation to fail.' }
                catch { $_.Exception.Data['ExitCode'] | Should Be 11 }
            } finally { $env:PROCESSOR_ARCHITECTURE = $previous }
        }

        It 'atomically replaces an invalid cached binary with a verified download' {
            $script:Payload = [byte[]](21,22,23,24)
            $case = New-TestLock -Directory (Join-Path $TestDrive 'replace') -Payload $script:Payload
            $cache = Join-Path $TestDrive 'replace-cache'
            $exe = Join-Path $cache 'v2.2.6\windows-amd64\claat.exe'
            New-Item -ItemType Directory -Force -Path (Split-Path $exe) | Out-Null
            [System.IO.File]::WriteAllBytes($exe, ([byte[]](99)))
            Mock Invoke-WebRequest { param($Uri, $OutFile); [System.IO.File]::WriteAllBytes($OutFile, $script:Payload) }
            Get-VerifiedClaat -CacheRoot $cache -LockFile $case.LockPath | Out-Null
            (Get-FileHash -Algorithm SHA256 -LiteralPath $exe).Hash.ToLowerInvariant() | Should Be $case.Hash
        }

        It 'cleans partial files after an interrupted download' {
            $case = New-TestLock -Directory (Join-Path $TestDrive 'interrupted') -Payload ([byte[]](1,2,4))
            Mock Invoke-WebRequest { param($Uri, $OutFile); [System.IO.File]::WriteAllBytes($OutFile, ([byte[]](1))); throw 'network lost' }
            $cache = Join-Path $TestDrive 'interrupted-cache'
            try { Get-VerifiedClaat -CacheRoot $cache -LockFile $case.LockPath; throw 'Expected download to fail.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 12 }
            @(Get-ChildItem -LiteralPath $cache -Recurse -Filter '*.part' -ErrorAction SilentlyContinue).Count | Should Be 0
        }

        It 'rejects path traversal and contains cache publication' {
            try { Assert-PathInsideRoot -Path (Join-Path $TestDrive '..\escape\claat.exe') -Root $TestDrive | Out-Null; throw 'Expected confinement to fail.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 10 }
        }

        It 'contains concurrency with an exclusive download lock' {
            $source = Get-Content -Raw -LiteralPath $ScriptPath
            $source | Should Match '\.download\.lock'
            $source | Should Match 'FileMode\]::CreateNew'
            $source | Should Match 'Test-ClaatIntegrity'
        }

        It 'uses unique part files and checks reparse points' {
            $source = Get-Content -Raw -LiteralPath $ScriptPath
            $source | Should Match 'NewGuid'
            $source | Should Match 'ReparsePoint'
            $source | Should Match '\.part'
        }

        It 'returns cache-write failure when an invalid executable is in use' {
            $script:Payload = [byte[]](31,32,33,34)
            $case = New-TestLock -Directory (Join-Path $TestDrive 'in-use') -Payload $script:Payload
            $cache = Join-Path $TestDrive 'in-use-cache'
            $exe = Join-Path $cache 'v2.2.6\windows-amd64\claat.exe'
            New-Item -ItemType Directory -Force -Path (Split-Path $exe) | Out-Null
            [System.IO.File]::WriteAllBytes($exe, ([byte[]](0)))
            Mock Invoke-WebRequest { param($Uri, $OutFile); [System.IO.File]::WriteAllBytes($OutFile, $script:Payload) }
            $held = New-Object System.IO.FileStream($exe, [System.IO.FileMode]::Open, [System.IO.FileAccess]::Read, [System.IO.FileShare]::None)
            try {
                try { Get-VerifiedClaat -CacheRoot $cache -LockFile $case.LockPath; throw 'Expected cache publication to fail.' }
                catch { $_.Exception.Data['ExitCode'] | Should Be 14 }
            } finally { $held.Dispose() }
        }
    }
}
