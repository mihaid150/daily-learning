[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern("^P\d{3}$")]
    [string]$Id,

    [Parameter(Mandatory = $true)]
    [string]$Title,

    [string]$ShortTitle,

    [ValidateSet("queued", "lesson-created", "in-review", "reviewed", "complete")]
    [string]$Status = "queued",

    [ValidateSet("foundational", "follow-up", "survey", "systems", "benchmark", "theory", "application")]
    [string]$PaperType = "follow-up",

    [ValidateSet("introductory", "foundational", "foundational-intermediate", "intermediate", "advanced")]
    [string]$Difficulty = "intermediate",

    [int]$Year,

    [string]$Venue,

    [string]$PreviousPaper,

    [string]$NextPaper,

    [switch]$AddToQueue,

    [string]$QueueNotes = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Format-WikiLink {
    param([string]$Value)

    if ([string]::IsNullOrWhiteSpace($Value)) {
        return ""
    }

    if ($Value.StartsWith("[[")) {
        return $Value
    }

    return "[[$Value]]"
}

$vaultRoot = Split-Path -Path $PSScriptRoot -Parent
$templatePath = Join-Path -Path $vaultRoot -ChildPath "90 Templates\Paper Note Template.md"
$paperFileName = "$Id - $Title.md"
$paperPath = Join-Path -Path $vaultRoot -ChildPath ("01 Papers\" + $paperFileName)
$diagramFolder = Join-Path -Path $vaultRoot -ChildPath ("99 Assets\Diagrams\" + $Id)
$queuePath = Join-Path -Path $vaultRoot -ChildPath "00 Dashboard\Paper Queue.md"

if (-not (Test-Path -LiteralPath $templatePath)) {
    throw "Paper template not found at $templatePath"
}

if (Test-Path -LiteralPath $paperPath) {
    throw "Paper note already exists at $paperPath"
}

$content = Get-Content -LiteralPath $templatePath -Raw
$lines = $content -split "\r?\n"
$resolvedShortTitle = if ([string]::IsNullOrWhiteSpace($ShortTitle)) { $Title } else { $ShortTitle }
$previousPaperLink = Format-WikiLink -Value $PreviousPaper
$nextPaperLink = Format-WikiLink -Value $NextPaper

for ($index = 0; $index -lt $lines.Count; $index++) {
    switch -Regex ($lines[$index]) {
        "^id:" { $lines[$index] = "id: $Id"; continue }
        "^title:" { $lines[$index] = "title: $Title"; continue }
        "^short_title:" { $lines[$index] = "short_title: $resolvedShortTitle"; continue }
        "^status:" { $lines[$index] = "status: $Status"; continue }
        "^year:" {
            $lines[$index] = if ($PSBoundParameters.ContainsKey("Year")) { "year: $Year" } else { "year:" }
            continue
        }
        "^venue:" {
            $lines[$index] = if ([string]::IsNullOrWhiteSpace($Venue)) { "venue:" } else { "venue: $Venue" }
            continue
        }
        "^difficulty:" { $lines[$index] = "difficulty: $Difficulty"; continue }
        "^paper_type:" { $lines[$index] = "paper_type: $PaperType"; continue }
        "^previous_paper:" {
            $lines[$index] = if ([string]::IsNullOrWhiteSpace($previousPaperLink)) { "previous_paper:" } else { "previous_paper: `"$previousPaperLink`"" }
            continue
        }
        "^next_paper:" {
            $lines[$index] = if ([string]::IsNullOrWhiteSpace($nextPaperLink)) { "next_paper:" } else { "next_paper: `"$nextPaperLink`"" }
            continue
        }
    }
}

$content = ($lines -join [Environment]::NewLine).Replace("<paper-id>", $Id)

New-Item -ItemType Directory -Path $diagramFolder -Force | Out-Null
Set-Content -LiteralPath $paperPath -Value $content

if ($AddToQueue) {
    if (-not (Test-Path -LiteralPath $queuePath)) {
        throw "Queue note not found at $queuePath"
    }

    $queueContent = Get-Content -LiteralPath $queuePath -Raw
    if ($queueContent -match ("(?m)^\|\s*" + [regex]::Escape($Id) + "\s*\|")) {
        throw "Queue note already contains an entry for $Id"
    }

    $queueNoteText = if ([string]::IsNullOrWhiteSpace($QueueNotes)) { "Created from template." } else { $QueueNotes }
    $queueRow = "| $Id | [[${Id} - $Title]] | $PaperType | $Status | $queueNoteText |"

    if ($queueContent -match "(?ms)(\r?\n)## Queue rule") {
        $queueContent = [regex]::Replace($queueContent, "(?ms)(\r?\n)## Queue rule", "`r`n$queueRow`r`n`r`n## Queue rule", 1)
        Set-Content -LiteralPath $queuePath -Value $queueContent
    }
    else {
        throw "Could not find the queue insertion point in $queuePath"
    }
}

Write-Host "Created paper note: $paperPath"
Write-Host "Created diagram folder: $diagramFolder"
if ($AddToQueue) {
    Write-Host "Updated queue note: $queuePath"
}
