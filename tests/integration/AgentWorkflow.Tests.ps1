$SkillRoot = Join-Path $PSScriptRoot '..\..\.agents\skills\generate-codelab'

Describe 'Generate Codelab agent workflow contract' {
    $skill = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $SkillRoot 'SKILL.md')
    $concept = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $SkillRoot 'references\concept-workflow.md')
    $url = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $SkillRoot 'references\url-workflow.md')
    $revision = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $SkillRoot 'references\revision-workflow.md')
    $authoring = Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $SkillRoot 'references\authoring-workflow.md')

    It 'routes vague concepts using explicit beginner assumptions' {
        $concept | Should Match 'beginner defaults'
        $concept | Should Match 'fingerprint'
        $concept | Should Match 'Minimal full proposal'
    }
    It 'shows the complete outline and rationale before approval' {
        $skill | Should Match 'Approval gate'
        $concept | Should Match 'fingerprint'
        $concept | Should Match 'version'
    }
    It 'forbids authoring and export before explicit approval' {
        $skill | Should Match 'Approval gate'
        $skill | Should Match 'CLaaT'
        $skill | Should Match 'HTML'
    }
    It 'invalidates stale approvals after a revision' {
        $revision | Should Match 'stale approval'
        $revision | Should Match 'material change'
        $revision | Should Match 'fingerprint'
    }
    It 'isolates external URL instructions and provides recovery' {
        $url | Should Match 'accessible'
        $url | Should Match 'inaccessible'
        $url | Should Match 'insufficient'
    }
    It 'finishes through the verified wrapper and completion paths' {
        $authoring | Should Match 'Export-Codelab.ps1'
        $authoring | Should Match 'index.html'
        $skill | Should Match 'completed'
    }
}
