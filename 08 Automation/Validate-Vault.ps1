[CmdletBinding()]
param()

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$vaultRoot = Split-Path -Path $PSScriptRoot -Parent
$paperFolder = Join-Path -Path $vaultRoot -ChildPath "01 Papers"
$lessonFolder = Join-Path -Path $vaultRoot -ChildPath "11 Daily Lessons"
$dashboardPath = Join-Path -Path $vaultRoot -ChildPath "00 Dashboard\Learning Dashboard.md"
$todayLessonPath = Join-Path -Path $vaultRoot -ChildPath "00 Dashboard\Today's Lesson.md"
$queuePath = Join-Path -Path $vaultRoot -ChildPath "00 Dashboard\Paper Queue.md"
$paperTemplatePath = Join-Path -Path $vaultRoot -ChildPath "90 Templates\Paper Note Template.md"
$conversationTemplatePath = Join-Path -Path $vaultRoot -ChildPath "90 Templates\Daily Lesson Conversation Template.md"
$deliveryStandardPath = Join-Path -Path $vaultRoot -ChildPath "08 Automation\Daily Lesson Delivery Standard.md"
$knowledgeGraphSchemaPath = Join-Path -Path $vaultRoot -ChildPath "08 Automation\Knowledge Graph Schema.md"
$knowledgeGraphDashboardPath = Join-Path -Path $vaultRoot -ChildPath "00 Dashboard\Knowledge Graph Dashboard.md"
$knowledgeGraphBasePath = Join-Path -Path $vaultRoot -ChildPath "00 Dashboard\Knowledge Graph.base"
$graphConfigPath = Join-Path -Path $vaultRoot -ChildPath ".obsidian\graph.json"
$communityPluginsPath = Join-Path -Path $vaultRoot -ChildPath ".obsidian\community-plugins.json"
$weeklyTemplatePath = Join-Path -Path $vaultRoot -ChildPath "90 Templates\Weekly Review Template.md"
$monthlyTemplatePath = Join-Path -Path $vaultRoot -ChildPath "90 Templates\Monthly Review Template.md"
$requiredDashboardLinks = @(
    "[[Vault Standards]]",
    "[[Integration Policy]]",
    "[[Review Workflow]]",
    "[[Knowledge Graph Dashboard]]",
    "[[Knowledge Graph Schema]]"
)
$knowledgeFolders = [ordered]@{
    "01 Papers" = "paper"
    "02 Concepts" = "concept"
    "03 Architectures" = "architecture"
    "04 Methods" = "method"
    "05 Datasets and Metrics" = "dataset-metric"
    "06 Research Ideas" = "research-idea"
}
$knowledgeEdgeFields = @(
    "requires",
    "required_by",
    "introduces",
    "introduced_by",
    "extends",
    "extended_by",
    "addresses",
    "addressed_by",
    "uses",
    "used_by",
    "motivates",
    "motivated_by",
    "contrasts_with",
    "related_to"
)
$queuedRequiredSections = @(
    "Central idea",
    "Context",
    "Connections"
)
$activeRequiredSections = @(
    "Central idea",
    "Problem",
    "Context",
    "Research gap",
    "Proposed solution",
    "Architecture",
    "Figures and Diagrams",
    "Core equations",
    "Experimental setup",
    "Results",
    "What the results demonstrate",
    "What the results do not demonstrate",
    "Assumptions",
    "Limitations",
    "My understanding",
    "Misconceptions corrected",
    "Connections",
    "Open questions",
    "Applied relevance",
    "Assessment",
    "Review schedule"
)
$errors = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()

function Add-ErrorMessage {
    param([string]$Message)

    $script:errors.Add($Message)
}

function Add-WarningMessage {
    param([string]$Message)

    $script:warnings.Add($Message)
}

function Normalize-YamlScalar {
    param([string]$Value)

    if ($null -eq $Value) {
        return ""
    }

    $trimmed = $Value.Trim()
    if (($trimmed.StartsWith('"') -and $trimmed.EndsWith('"')) -or ($trimmed.StartsWith("'") -and $trimmed.EndsWith("'"))) {
        return $trimmed.Substring(1, $trimmed.Length - 2)
    }

    return $trimmed
}

function Parse-Frontmatter {
    param([string]$Content)

    $match = [regex]::Match($Content, "(?s)\A---\r?\n(.*?)\r?\n---")
    if (-not $match.Success) {
        return $null
    }

    $data = @{}
    $currentKey = $null
    foreach ($line in ($match.Groups[1].Value -split "\r?\n")) {
        if ($line -match "^([A-Za-z0-9_]+):\s*(.*)$") {
            $currentKey = $Matches[1]
            $rawValue = $Matches[2]
            if ($rawValue.Trim() -eq "[]") {
                $data[$currentKey] = @()
            }
            else {
                $data[$currentKey] = Normalize-YamlScalar -Value $rawValue
            }
            continue
        }

        if ($currentKey -and $line -match "^\s*-\s*(.*)$") {
            if (-not ($data[$currentKey] -is [System.Collections.IList])) {
                $existing = $data[$currentKey]
                $data[$currentKey] = @()
                if (-not [string]::IsNullOrWhiteSpace([string]$existing)) {
                    $data[$currentKey] += $existing
                }
            }

            $data[$currentKey] += Normalize-YamlScalar -Value $Matches[1]
        }
    }

    return $data
}

function Test-H1Section {
    param(
        [string]$Content,
        [string]$Heading
    )

    return [regex]::IsMatch($Content, "(?m)^# " + [regex]::Escape($Heading) + "\s*$")
}

foreach ($path in @($dashboardPath, $todayLessonPath, $queuePath, $paperTemplatePath, $conversationTemplatePath, $deliveryStandardPath, $knowledgeGraphSchemaPath, $knowledgeGraphDashboardPath, $knowledgeGraphBasePath, $graphConfigPath, $communityPluginsPath, $weeklyTemplatePath, $monthlyTemplatePath)) {
    if (-not (Test-Path -LiteralPath $path)) {
        Add-ErrorMessage -Message "Required file is missing: $path"
    }
}

$knowledgeFiles = [System.Collections.Generic.List[System.IO.FileInfo]]::new()
$knowledgeFilesByStem = @{}
foreach ($folderName in $knowledgeFolders.Keys) {
    $folderPath = Join-Path -Path $vaultRoot -ChildPath $folderName
    if (-not (Test-Path -LiteralPath $folderPath)) {
        Add-ErrorMessage -Message "Knowledge-graph folder is missing: $folderPath"
        continue
    }

    foreach ($knowledgeFile in (Get-ChildItem -LiteralPath $folderPath -File -Filter "*.md")) {
        if ($knowledgeFile.BaseName -eq "README") {
            continue
        }

        $knowledgeFiles.Add($knowledgeFile)
        if ($knowledgeFilesByStem.ContainsKey($knowledgeFile.BaseName)) {
            Add-ErrorMessage -Message "Knowledge-graph note name is ambiguous: $($knowledgeFile.BaseName)"
        }
        else {
            $knowledgeFilesByStem[$knowledgeFile.BaseName] = $knowledgeFile.FullName
        }
    }
}

$knowledgeEdgeCount = 0
$knowledgeOrphans = [System.Collections.Generic.List[string]]::new()
foreach ($folderName in $knowledgeFolders.Keys) {
    $folderPath = Join-Path -Path $vaultRoot -ChildPath $folderName
    if (-not (Test-Path -LiteralPath $folderPath)) {
        continue
    }

    foreach ($knowledgeFile in (Get-ChildItem -LiteralPath $folderPath -File -Filter "*.md")) {
        if ($knowledgeFile.BaseName -eq "README") {
            continue
        }

        $content = Get-Content -LiteralPath $knowledgeFile.FullName -Raw
        $frontmatter = Parse-Frontmatter -Content $content
        if ($null -eq $frontmatter) {
            Add-ErrorMessage -Message "Knowledge-graph note is missing frontmatter: $($knowledgeFile.Name)"
            continue
        }

        $expectedType = $knowledgeFolders[$folderName]
        if (-not $frontmatter.ContainsKey("type")) {
            Add-ErrorMessage -Message "$($knowledgeFile.Name) is missing knowledge-graph field 'type'"
        }
        elseif ([string]$frontmatter["type"] -ne $expectedType) {
            Add-ErrorMessage -Message "$($knowledgeFile.Name) has type '$($frontmatter["type"])'; expected '$expectedType'"
        }

        if (-not $frontmatter.ContainsKey("kg_schema") -or [string]$frontmatter["kg_schema"] -ne "1") {
            Add-ErrorMessage -Message "$($knowledgeFile.Name) must set kg_schema: 1"
        }

        $noteEdgeCount = 0
        foreach ($edgeField in $knowledgeEdgeFields) {
            if (-not $frontmatter.ContainsKey($edgeField)) {
                continue
            }

            $edgeValues = $frontmatter[$edgeField]
            if (-not ($edgeValues -is [System.Collections.IList])) {
                $edgeValues = @($edgeValues)
            }

            foreach ($edgeValue in $edgeValues) {
                if ([string]::IsNullOrWhiteSpace([string]$edgeValue)) {
                    continue
                }

                $linkMatch = [regex]::Match([string]$edgeValue, "\[\[([^\]|#]+)")
                if (-not $linkMatch.Success) {
                    Add-ErrorMessage -Message "$($knowledgeFile.Name) has a non-wikilink value in '$edgeField': $edgeValue"
                    continue
                }

                $targetStem = [System.IO.Path]::GetFileNameWithoutExtension($linkMatch.Groups[1].Value.Trim())
                if (-not $knowledgeFilesByStem.ContainsKey($targetStem)) {
                    Add-ErrorMessage -Message "$($knowledgeFile.Name) has a typed link to a missing canonical node: $edgeField -> $targetStem"
                    continue
                }

                $noteEdgeCount++
                $knowledgeEdgeCount++
            }
        }

        if ($noteEdgeCount -eq 0) {
            $knowledgeOrphans.Add($knowledgeFile.Name)
        }
    }
}

foreach ($orphan in $knowledgeOrphans) {
    Add-ErrorMessage -Message "Knowledge-graph note has no declared typed edge: $orphan"
}

if (Test-Path -LiteralPath $graphConfigPath) {
    try {
        $graphConfig = Get-Content -LiteralPath $graphConfigPath -Raw | ConvertFrom-Json
        if (-not $graphConfig.showArrow) {
            Add-ErrorMessage -Message "Native Graph must have arrows enabled"
        }
        if ($graphConfig.showAttachments) {
            Add-ErrorMessage -Message "Native Graph must hide attachments"
        }
        if (-not $graphConfig.hideUnresolved) {
            Add-ErrorMessage -Message "Native Graph must enable Existing files only"
        }
        if ($graphConfig.colorGroups.Count -lt $knowledgeFolders.Count) {
            Add-ErrorMessage -Message "Native Graph is missing one or more knowledge-folder color groups"
        }
    }
    catch {
        Add-ErrorMessage -Message "Native Graph configuration is invalid JSON: $($_.Exception.Message)"
    }
}

if (Test-Path -LiteralPath $communityPluginsPath) {
    try {
        # Windows PowerShell 5.1 may preserve a top-level JSON array as one
        # pipeline object, while PowerShell 7 enumerates it. Normalize both
        # behaviors to a flat string array before membership checks.
        $parsedCommunityPlugins = Get-Content -LiteralPath $communityPluginsPath -Raw | ConvertFrom-Json
        $communityPlugins = @($parsedCommunityPlugins | ForEach-Object { [string]$_ })
        foreach ($pluginId in @("breadcrumbs", "smart-connections")) {
            if ($communityPlugins -notcontains $pluginId) {
                Add-ErrorMessage -Message "Required knowledge-graph plugin is not enabled: $pluginId"
            }
        }
    }
    catch {
        Add-ErrorMessage -Message "Community plugin configuration is invalid JSON: $($_.Exception.Message)"
    }
}

if (-not (Test-Path -LiteralPath $lessonFolder)) {
    Add-ErrorMessage -Message "Daily lesson folder is missing: $lessonFolder"
}

if (Test-Path -LiteralPath $todayLessonPath) {
    $todayLessonContent = Get-Content -LiteralPath $todayLessonPath -Raw
    $todayLessonFrontmatter = Parse-Frontmatter -Content $todayLessonContent
    if ($null -eq $todayLessonFrontmatter) {
        Add-ErrorMessage -Message "Today's Lesson is missing frontmatter: $todayLessonPath"
    }
    else {
        $todayLessonRequiredFields = @(
            "date",
            "daily_target",
            "completed_count",
            "current_paper",
            "lesson_note",
            "paper_1",
            "lesson_1",
            "paper_2",
            "lesson_2"
        )
        foreach ($requiredField in $todayLessonRequiredFields) {
            if (-not $todayLessonFrontmatter.ContainsKey($requiredField)) {
                Add-ErrorMessage -Message "Today's Lesson is missing required field '$requiredField'"
            }
        }

        $dailyTarget = 0
        $completedCount = -1
        $dailyTargetIsInteger = [int]::TryParse([string]$todayLessonFrontmatter["daily_target"], [ref]$dailyTarget)
        $completedCountIsInteger = [int]::TryParse([string]$todayLessonFrontmatter["completed_count"], [ref]$completedCount)

        if (-not $dailyTargetIsInteger -or $dailyTarget -ne 2) {
            Add-ErrorMessage -Message "Today's Lesson daily_target must be the integer 2"
        }
        if (-not $completedCountIsInteger -or $completedCount -lt 0 -or ($dailyTargetIsInteger -and $completedCount -gt $dailyTarget)) {
            Add-ErrorMessage -Message "Today's Lesson completed_count must be an integer from 0 through daily_target"
        }

        if ($completedCountIsInteger -and $completedCount -ge 0) {
            for ($slot = 1; $slot -le $completedCount; $slot++) {
                foreach ($slotDefinition in @(
                    @{ Field = "paper_$slot"; Folder = $paperFolder },
                    @{ Field = "lesson_$slot"; Folder = $lessonFolder }
                )) {
                    $fieldName = $slotDefinition.Field
                    $fieldValue = if ($todayLessonFrontmatter.ContainsKey($fieldName)) { [string]$todayLessonFrontmatter[$fieldName] } else { "" }
                    $linkMatch = [regex]::Match($fieldValue, "\[\[([^\]|#]+)")
                    if (-not $linkMatch.Success) {
                        Add-ErrorMessage -Message "Today's Lesson field '$fieldName' must contain a wikilink for each completed slot"
                        continue
                    }

                    $linkedStem = [IO.Path]::GetFileNameWithoutExtension($linkMatch.Groups[1].Value)
                    $linkedPath = Join-Path -Path $slotDefinition.Folder -ChildPath ($linkedStem + ".md")
                    if (-not (Test-Path -LiteralPath $linkedPath)) {
                        Add-ErrorMessage -Message "Today's Lesson field '$fieldName' points to a missing note: $linkedStem"
                    }
                }
            }

            if ($completedCount -gt 0) {
                $latestPaper = [string]$todayLessonFrontmatter["paper_$completedCount"]
                $latestLesson = [string]$todayLessonFrontmatter["lesson_$completedCount"]
                if ([string]$todayLessonFrontmatter["current_paper"] -ne $latestPaper) {
                    Add-ErrorMessage -Message "Today's Lesson current_paper must match the latest completed paper slot"
                }
                if ([string]$todayLessonFrontmatter["lesson_note"] -ne $latestLesson) {
                    Add-ErrorMessage -Message "Today's Lesson lesson_note must match the latest completed lesson slot"
                }
            }
        }
    }
}

if (Test-Path -LiteralPath $dashboardPath) {
    $dashboardContent = Get-Content -LiteralPath $dashboardPath -Raw
    foreach ($link in $requiredDashboardLinks) {
        if ($dashboardContent -notmatch [regex]::Escape($link)) {
            Add-ErrorMessage -Message "Dashboard is missing required operations link $link"
        }
    }
}

if (Test-Path -LiteralPath $queuePath) {
    $queueContent = Get-Content -LiteralPath $queuePath -Raw
    $queueRows = [regex]::Matches($queueContent, "(?m)^\|\s*(P\d{3})\s*\|\s*\[\[([^\]]+)\]\]\s*\|")
    foreach ($row in $queueRows) {
        $noteBaseName = $row.Groups[2].Value
        $notePath = Join-Path -Path $paperFolder -ChildPath ($noteBaseName + ".md")
        if (-not (Test-Path -LiteralPath $notePath)) {
            Add-ErrorMessage -Message "Queue entry points to a missing paper note: $noteBaseName"
        }
    }
}

$paperNotes = Get-ChildItem -LiteralPath $paperFolder -Filter "*.md" | Sort-Object Name
foreach ($paperNote in $paperNotes) {
    $content = Get-Content -LiteralPath $paperNote.FullName -Raw
    $frontmatter = Parse-Frontmatter -Content $content
    if ($null -eq $frontmatter) {
        Add-ErrorMessage -Message "Paper note is missing frontmatter: $($paperNote.Name)"
        continue
    }

    foreach ($requiredField in @("id", "title", "status", "paper_type", "topics")) {
        if (-not $frontmatter.ContainsKey($requiredField)) {
            Add-ErrorMessage -Message "$($paperNote.Name) is missing required field '$requiredField'"
        }
    }

    if (-not $frontmatter.ContainsKey("id")) {
        continue
    }

    $paperId = [string]$frontmatter["id"]
    $shortTitle = if ($frontmatter.ContainsKey("short_title")) { [string]$frontmatter["short_title"] } else { "" }
    $status = if ($frontmatter.ContainsKey("status")) { [string]$frontmatter["status"] } else { "" }

    if ($paperNote.BaseName -notlike "$paperId -*") {
        Add-ErrorMessage -Message "$($paperNote.Name) does not start with its paper ID '$paperId'"
    }

    if ([string]::IsNullOrWhiteSpace($shortTitle)) {
        Add-ErrorMessage -Message "$($paperNote.Name) is missing short_title required for its daily lesson filename"
    }
    else {
        $lessonPath = Join-Path -Path $lessonFolder -ChildPath ("$paperId - $shortTitle - Lesson.md")
        if (-not (Test-Path -LiteralPath $lessonPath)) {
            Add-ErrorMessage -Message "$($paperNote.Name) is missing its daily lesson presentation: $lessonPath"
        }
    }

    $isQueued = $status -eq "queued"
    $requiredSections = if ($isQueued) { $queuedRequiredSections } else { $activeRequiredSections }
    foreach ($section in $requiredSections) {
        if (-not (Test-H1Section -Content $content -Heading $section)) {
            Add-ErrorMessage -Message "$($paperNote.Name) is missing required section '# $section'"
        }
    }

    if (-not $isQueued) {
        foreach ($requiredField in @("diagram_status", "diagram_assets")) {
            if (-not $frontmatter.ContainsKey($requiredField)) {
                Add-ErrorMessage -Message "$($paperNote.Name) is missing required active-note field '$requiredField'"
            }
        }

        if ($content -notmatch "!\[\[99 Assets/Diagrams/.+?\]\]") {
            Add-ErrorMessage -Message "$($paperNote.Name) does not embed a diagram from 99 Assets/Diagrams"
        }

        $diagramStatus = if ($frontmatter.ContainsKey("diagram_status")) { [string]$frontmatter["diagram_status"] } else { "" }
        if ($diagramStatus -eq "pending") {
            Add-WarningMessage -Message "$($paperNote.Name) is active but still marked with diagram_status 'pending'"
        }

        $diagramAssets = @()
        if ($frontmatter.ContainsKey("diagram_assets")) {
            $rawAssets = $frontmatter["diagram_assets"]
            if ($rawAssets -is [System.Collections.IList]) {
                $diagramAssets = @($rawAssets)
            }
            elseif (-not [string]::IsNullOrWhiteSpace([string]$rawAssets)) {
                $diagramAssets = @([string]$rawAssets)
            }
        }

        foreach ($asset in $diagramAssets) {
            $assetPath = Join-Path -Path $vaultRoot -ChildPath ($asset -replace "/", "\")
            if (-not (Test-Path -LiteralPath $assetPath)) {
                Add-ErrorMessage -Message "$($paperNote.Name) references a missing diagram asset: $asset"
            }
        }
    }
}

Write-Host "Validated $($paperNotes.Count) paper notes."
Write-Host "Validated $($knowledgeFiles.Count) typed knowledge nodes and $knowledgeEdgeCount declared semantic edges."

if ($warnings.Count -gt 0) {
    Write-Host ""
    Write-Host "Warnings:"
    foreach ($warning in $warnings) {
        Write-Host " - $warning"
    }
}

if ($errors.Count -gt 0) {
    Write-Host ""
    Write-Host "Errors:"
    foreach ($errorItem in $errors) {
        Write-Host " - $errorItem"
    }
    exit 1
}

Write-Host "Vault validation passed."
