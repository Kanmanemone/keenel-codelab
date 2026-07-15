$ScriptPath = Join-Path $PSScriptRoot '..\..\scripts\Export-Codelab.ps1'
$FixturePath = Join-Path $PSScriptRoot '..\fixtures\minimal-codelab.md'

Describe 'Export-Codelab' {
    It 'has an implementation script' {
        (Test-Path -LiteralPath $ScriptPath) | Should Be $true
    }

    if (Test-Path -LiteralPath $ScriptPath) {
        . $ScriptPath

        It 'accepts the minimal fixture and extracts its id and two steps' {
            $model = Test-CodelabMarkdown -Source $FixturePath
            $model.Id | Should Be 'minimal-codelab'
            $model.Title | Should Match 'Codelab$'
            $model.Steps.Count | Should Be 2
        }

        It 'rejects missing metadata with exit code 20' {
            $invalid = Join-Path $TestDrive 'invalid.md'
            "# 제목`n`n## 단계`nDuration: 0:01:00`n" | Set-Content -Encoding UTF8 -LiteralPath $invalid
            try {
                Test-CodelabMarkdown -Source $invalid | Out-Null
                throw 'Expected source validation to fail.'
            } catch {
                $_.Exception.Data['ExitCode'] | Should Be 20
            }
        }

        It 'rejects an unsafe request id with exit code 20' {
            try {
                Assert-SafeIdentifier -Value '..\escape' -Name 'RequestId' | Out-Null
                throw 'Expected identifier validation to fail.'
            } catch {
                $_.Exception.Data['ExitCode'] | Should Be 20
            }
        }

        It 'rejects corrupt and oversized Markdown sources' {
            $corrupt = Join-Path $TestDrive 'corrupt.md'
            [System.IO.File]::WriteAllBytes($corrupt, ([byte[]](0,1,2,3)))
            try { Test-CodelabMarkdown -Source $corrupt | Out-Null; throw 'Expected corrupt source to fail.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 20 }

            $oversized = Join-Path $TestDrive 'oversized.md'
            $stream = [System.IO.File]::Create($oversized)
            try { $stream.SetLength(1MB + 1) } finally { $stream.Dispose() }
            try { Test-CodelabMarkdown -Source $oversized | Out-Null; throw 'Expected oversized source to fail.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 20 }
        }

        It 'uses an argument array and confines source and output paths' {
            $source = Get-Content -Raw -LiteralPath $ScriptPath
            $source | Should Match '\$arguments\s*=\s*@\('
            $source | Should Match '& \$claat @arguments'
            $source | Should Match 'Assert-ExportPathInsideRoot'
        }

        It 'rejects a missing generated local asset with exit code 23' {
            $directory = Join-Path $TestDrive 'asset-check'
            New-Item -ItemType Directory -Force -Path $directory | Out-Null
            '<html><head><title>Demo</title><link href="missing.css"></head><body>Step</body></html>' | Set-Content -Encoding UTF8 -LiteralPath (Join-Path $directory 'index.html')
            '{}' | Set-Content -Encoding UTF8 -LiteralPath (Join-Path $directory 'codelab.json')
            $model = [pscustomobject]@{ Title = 'Demo'; Steps = @('Step') }
            try { Assert-GeneratedCodelab -Directory $directory -Model $model | Out-Null; throw 'Expected missing asset to fail.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 23 }
        }

        It 'exports the official fixture and verifies title steps manifests and hashes' {
            $output = Join-Path $TestDrive 'official-output'
            $index = Invoke-CodelabExport -Source $FixturePath -RequestId 'official-test' -OutputRoot $output
            (Test-Path -LiteralPath $index) | Should Be $true
            (Test-Path -LiteralPath (Join-Path (Split-Path $index) 'codelab.json')) | Should Be $true
            $html = Get-Content -Raw -Encoding UTF8 -LiteralPath $index
            $html | Should Match ([regex]::Escape((Test-CodelabMarkdown -Source $FixturePath).Title))
            foreach ($step in (Test-CodelabMarkdown -Source $FixturePath).Steps) { $html | Should Match ([regex]::Escape($step)) }
            (Get-FileHash -Algorithm SHA256 -LiteralPath $FixturePath).Hash.Length | Should Be 64
            $lock = Read-ClaatLock -LockFile (Join-Path $PSScriptRoot '..\..\config\claat.lock.json')
            $tool = Get-VerifiedClaat
            (Get-FileHash -Algorithm SHA256 -LiteralPath $tool).Hash.ToLowerInvariant() | Should Be $lock.sha256
        }

        It 'propagates a CLaaT process failure with exit code 22' {
            $fake = Join-Path $TestDrive 'fail.cmd'
            "@echo off`r`nexit /b 7`r`n" | Set-Content -Encoding ASCII -LiteralPath $fake
            Mock Get-VerifiedClaat { $fake }
            try { Invoke-CodelabExport -Source $FixturePath -RequestId 'tool-failure' -OutputRoot (Join-Path $TestDrive 'tool-output'); throw 'Expected tool failure.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 22 }
        }

        It 'rejects missing staging output and preserves a prior package' {
            $fake = Join-Path $TestDrive 'no-output.cmd'
            "@echo off`r`nexit /b 0`r`n" | Set-Content -Encoding ASCII -LiteralPath $fake
            Mock Get-VerifiedClaat { $fake }
            $output = Join-Path $TestDrive 'preserve-output'
            $prior = Join-Path $output 'preserve\minimal-codelab'
            New-Item -ItemType Directory -Force -Path $prior | Out-Null
            'keep' | Set-Content -Encoding ASCII -LiteralPath (Join-Path $prior 'marker.txt')
            try { Invoke-CodelabExport -Source $FixturePath -RequestId 'preserve' -OutputRoot $output; throw 'Expected staging validation to fail.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 23 }
            (Get-Content -Raw -LiteralPath (Join-Path $prior 'marker.txt')).Trim() | Should Be 'keep'
        }

        It 'rejects a source outside the repository root' {
            $outside = Join-Path $TestDrive 'outside.md'
            Copy-Item -LiteralPath $FixturePath -Destination $outside
            try { Invoke-CodelabExport -Source $outside -RequestId 'outside' -OutputRoot (Join-Path $TestDrive 'outside-output'); throw 'Expected confinement to fail.' }
            catch { $_.Exception.Data['ExitCode'] | Should Be 20 }
        }

        It 'passes a shell metacharacter source path as one native argument' {
            $repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
            $sourceDirectory = Join-Path $repoRoot ('.tmp\path & safe-' + [Guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Force -Path $sourceDirectory | Out-Null
            $source = Join-Path $sourceDirectory 'fixture & safe.md'
            Copy-Item -LiteralPath $FixturePath -Destination $source
            try {
                $index = powershell -NoProfile -ExecutionPolicy Bypass -File $ScriptPath -Source $source -RequestId 'safe-arguments' -OutputRoot (Join-Path $TestDrive 'safe-output') -PassThru
                $LASTEXITCODE | Should Be 0
                (Test-Path -LiteralPath $index) | Should Be $true
            } finally { Remove-Item -LiteralPath $sourceDirectory -Recurse -Force -ErrorAction SilentlyContinue }
        }
    }
}
