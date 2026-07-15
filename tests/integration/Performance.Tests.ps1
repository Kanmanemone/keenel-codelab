$ExportScript = Join-Path $PSScriptRoot '..\..\scripts\Export-Codelab.ps1'
. $ExportScript

function New-PerformanceCodelab {
    param([string]$Path, [int]$StepCount, [int]$PaddingBytes = 0)
    $builder = New-Object System.Text.StringBuilder
    [void]$builder.Append("author: Performance Test`nsummary: Verify cached export timing`nid: performance-codelab`ncategories: test`nenvironments: Web`nstatus: Published`n`n# Performance Codelab`n`n")
    for ($index = 1; $index -le $StepCount; $index++) {
        [void]$builder.Append("## Step $index`nDuration: 0:00:01`n`nPurpose: verify step $index.`n`nAction: observe this step.`n`nDone: Step $index is visible.`n`nRecovery: retry the export.`n`nNext: continue.`n`n")
    }
    if ($PaddingBytes -gt 0) {
        [void]$builder.Append("`n<!-- ")
        [void]$builder.Append(('x' * $PaddingBytes))
        [void]$builder.Append(" -->`n")
    }
    [System.IO.File]::WriteAllText($Path, $builder.ToString(), (New-Object System.Text.UTF8Encoding($false)))
}

Describe 'Codelab export performance' {
    $repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
    $sourceRoot = Join-Path $repoRoot ('.tmp\performance-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path $sourceRoot | Out-Null

    It 'prepares the first clean-cache download within 60 seconds' {
        $cache = Join-Path $repoRoot '.tmp\performance-first-download'
        $watch = [System.Diagnostics.Stopwatch]::StartNew()
        $tool = Get-VerifiedClaat -CacheRoot $cache
        $watch.Stop()
        (Test-Path -LiteralPath $tool) | Should Be $true
        ($watch.Elapsed.TotalSeconds -lt 60) | Should Be $true
        Write-Host ('FIRST_DOWNLOAD_SECONDS={0:N3}' -f $watch.Elapsed.TotalSeconds)
    }

    It 'exports a cached near-1MB source within 10 seconds' {
        $source = Join-Path $sourceRoot 'one-megabyte.md'
        New-PerformanceCodelab -Path $source -StepCount 2 -PaddingBytes 900000
        $watch = [System.Diagnostics.Stopwatch]::StartNew()
        $index = Invoke-CodelabExport -Source $source -RequestId 'perf-size' -OutputRoot (Join-Path $TestDrive 'size-output')
        $watch.Stop()
        (Test-Path -LiteralPath $index) | Should Be $true
        ($watch.Elapsed.TotalSeconds -lt 10) | Should Be $true
        Write-Host ('ONE_MB_EXPORT_SECONDS={0:N3}' -f $watch.Elapsed.TotalSeconds)
    }

    It 'exports 30 approved steps within 10 seconds' {
        $source = Join-Path $sourceRoot 'thirty-steps.md'
        New-PerformanceCodelab -Path $source -StepCount 30
        $watch = [System.Diagnostics.Stopwatch]::StartNew()
        $index = Invoke-CodelabExport -Source $source -RequestId 'perf-steps' -OutputRoot (Join-Path $TestDrive 'steps-output')
        $watch.Stop()
        (Test-Path -LiteralPath $index) | Should Be $true
        ($watch.Elapsed.TotalSeconds -lt 10) | Should Be $true
        Write-Host ('THIRTY_STEP_EXPORT_SECONDS={0:N3}' -f $watch.Elapsed.TotalSeconds)
    }

    Remove-Item -LiteralPath $sourceRoot -Recurse -Force -ErrorAction SilentlyContinue
}
