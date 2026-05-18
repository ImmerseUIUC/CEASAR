[CmdletBinding()]
param(
    [string]$BacklogPath,
    [string]$Repo = 'ImmerseUIUC/CEASAR',
    [string]$OutputPath,
    [switch]$IncludeTracked,
    [switch]$Apply,
    [string]$ProjectOwner,
    [int]$ProjectNumber
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($BacklogPath)) {
    $BacklogPath = Join-Path $PSScriptRoot '..\docs\roadmap\PORTING_BACKLOG.md'
}

function Split-MarkdownRow {
    param([Parameter(Mandatory = $true)][string]$Line)

    $trimmed = $Line.Trim()
    if ($trimmed.StartsWith('|')) {
        $trimmed = $trimmed.Substring(1)
    }
    if ($trimmed.EndsWith('|')) {
        $trimmed = $trimmed.Substring(0, $trimmed.Length - 1)
    }

    return @($trimmed -split '\|' | ForEach-Object { $_.Trim() })
}

function Get-MarkdownTableRows {
    param([string[]]$Lines)

    $headerIndex = -1
    for ($i = 0; $i -lt $Lines.Count; $i++) {
        if ($Lines[$i] -match '^\|\s*ID\s*\|' -and $Lines[$i] -match 'GitHub Issue') {
            $headerIndex = $i
            break
        }
    }

    if ($headerIndex -lt 0) {
        throw "Could not find roadmap backlog table header in $BacklogPath."
    }

    $headers = Split-MarkdownRow -Line $Lines[$headerIndex]
    $rows = @()

    for ($i = $headerIndex + 2; $i -lt $Lines.Count; $i++) {
        $line = $Lines[$i]
        if ($line -notmatch '^\s*\|') {
            break
        }
        if ($line -match '^\s*\|\s*[-: ]+\|') {
            continue
        }

        $cells = Split-MarkdownRow -Line $line
        if ($cells.Count -lt $headers.Count) {
            continue
        }

        $row = [ordered]@{}
        for ($h = 0; $h -lt $headers.Count; $h++) {
            $row[$headers[$h]] = $cells[$h]
        }
        $rows += [PSCustomObject]$row
    }

    return $rows
}

function ConvertTo-LabelName {
    param([Parameter(Mandatory = $true)][string]$Value)

    return ($Value.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
}

function New-IssueDraft {
    param([Parameter(Mandatory = $true)]$Task)

    $workstreamLabel = 'workstream:' + (ConvertTo-LabelName -Value $Task.Workstream)
    $priorityLabel = $Task.Priority.ToLowerInvariant()
    $title = '[{0}] {1}' -f $Task.ID, ($Task.Task -replace '`', '')

    $body = @"
## Roadmap Task
- ID: $($Task.ID)
- Priority: $($Task.Priority)
- Workstream: $($Task.Workstream)
- Roadmap phase: $($Task.'Roadmap Phase')
- Owner: $($Task.Owner)
- Environment: $($Task.Environment)
- Depends on: $($Task.'Depends On')

## Task
$($Task.Task -replace '`', '')

## Evidence Gate
- Evidence path: $($Task.Evidence -replace '`', '')
- DONE requires the evidence path to exist and support the completion claim.
- BLOCKED requires blocker details and a concrete next action.

## Next Action
$($Task.'Next Action' -replace '`', '')

## Continuity Checklist
- [ ] Update docs/roadmap/PORTING_BACKLOG.md.
- [ ] Add or update the evidence artifact.
- [ ] Log major technical decisions in docs/decisions/DECISION_LOG.md.
- [ ] Update HANDOFF.md before ending a substantial session.
"@

    return [PSCustomObject]@{
        Id = $Task.ID
        Title = $title
        Labels = @('roadmap', $priorityLabel, $workstreamLabel)
        ProjectFields = [PSCustomObject]@{
            Status = $Task.Status
            Priority = $Task.Priority
            Workstream = $Task.Workstream
            RoadmapPhase = $Task.'Roadmap Phase'
            EvidencePath = ($Task.Evidence -replace '`', '')
            DependsOn = $Task.'Depends On'
        }
        Body = $body
    }
}

if (-not (Test-Path -LiteralPath $BacklogPath)) {
    throw "Backlog path not found: $BacklogPath"
}

$lines = Get-Content -LiteralPath $BacklogPath
$tasks = Get-MarkdownTableRows -Lines $lines
$drafts = @()

foreach ($task in $tasks) {
    $issueValue = [string]$task.'GitHub Issue'
    $alreadyTracked = $issueValue -match '#[0-9]+' -or $issueValue -match '^https?://'

    if ($alreadyTracked -and -not $IncludeTracked) {
        continue
    }

    $drafts += New-IssueDraft -Task $task
}

if ($OutputPath) {
    $outputDir = Split-Path -Parent $OutputPath
    if ($outputDir -and -not (Test-Path -LiteralPath $outputDir)) {
        New-Item -ItemType Directory -Force -Path $outputDir | Out-Null
    }
    $drafts | ConvertTo-Json -Depth 8 | Set-Content -LiteralPath $OutputPath -Encoding ascii
    Write-Host "Wrote $($drafts.Count) issue draft(s) to $OutputPath"
}

if (-not $Apply) {
    if (-not $OutputPath) {
        $drafts | ConvertTo-Json -Depth 8
    }
    exit 0
}

if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
    throw "GitHub CLI 'gh' was not found. Install gh or run without -Apply to export drafts."
}

foreach ($draft in $drafts) {
    $safeId = ConvertTo-LabelName -Value $draft.Id
    $bodyPath = Join-Path ([System.IO.Path]::GetTempPath()) ("ceasar-roadmap-$safeId.md")
    Set-Content -LiteralPath $bodyPath -Value $draft.Body -Encoding ascii

    $args = @(
        'issue', 'create',
        '--repo', $Repo,
        '--title', $draft.Title,
        '--body-file', $bodyPath,
        '--label', ($draft.Labels -join ',')
    )

    $issueUrl = (& gh @args)
    if ($LASTEXITCODE -ne 0) {
        throw "gh issue create failed for $($draft.Id)."
    }

    $issueUrl = ($issueUrl | Select-Object -Last 1).Trim()
    Write-Host "Created $($draft.Id): $issueUrl"

    if ($ProjectOwner -and $ProjectNumber -gt 0) {
        & gh project item-add $ProjectNumber --owner $ProjectOwner --url $issueUrl | Out-Host
        if ($LASTEXITCODE -ne 0) {
            throw "gh project item-add failed for $($draft.Id)."
        }
    }
}
