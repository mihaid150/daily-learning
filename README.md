# Daily ML Literature

This folder is now structured as an Obsidian vault for your long-term machine learning literature workflow.

## Open this folder in Obsidian

1. Open Obsidian.
2. Choose `Open folder as vault`.
3. Select `C:\PersonalWork\DailyLearning`.
4. Start from [[00 Dashboard/Learning Dashboard|Learning Dashboard]].

## What is configured here

- `.obsidian/` enables this folder to behave as an Obsidian vault.
- `00 Dashboard/` is the main entry point.
- `01 Papers/` stores one canonical note per paper.
- `09 Inbox/` stores plugin-imported material that has not been distilled yet.
- `10 Flashcards/` stores deliberate flashcard source notes.
- `11 Daily Lessons/` stores the readable classroom presentation for each delivered paper.
- `02 Concepts/` stores reusable ideas that appear across papers.
- `07 Reviews/` stores weekly and monthly synthesis notes.
- `08 Automation/` stores the local workflow and daily task configuration.
- `90 Templates/` stores the templates referenced by the workflow.
- `99 Assets/Diagrams/` stores embedded paper figures and reconstructed diagram assets.
- `99 Assets/Excalidraw/` stores working diagram drafts before final SVG export.

## Operations entry points

Use these notes as the operational source of truth:

- [[08 Automation/Vault Standards|Vault Standards]]
- [[08 Automation/Integration Policy|Integration Policy]]
- [[08 Automation/Plugin Runbook|Plugin Runbook]]
- [[08 Automation/Review Workflow|Review Workflow]]
- [[08 Automation/daily-paper-config.yaml]]
- [[08 Automation/Diagram Workflow|Diagram Workflow]]

Use these local scripts to keep the vault consistent:

- `powershell -ExecutionPolicy Bypass -File ".\08 Automation\New-PaperNote.ps1" -Id P006 -Title "Paper Title"`
- `powershell -ExecutionPolicy Bypass -File ".\08 Automation\Validate-Vault.ps1"`

## Workflow implemented from the transcript

- ChatGPT conversation = classroom
- Zotero = library
- Obsidian = personal textbook
- Weekly review = synthesis and examination

The detailed source transcript remains in [[DailyLearn_Chat_Transcript]] and the distilled notes live in the vault folders.

## External items still requiring your app connections

These were mentioned in the transcript but cannot be fully configured from inside this folder alone:

- Zotero collections, citation-key generation, and any export bridge into Obsidian
- Better BibTeX auto-export from Zotero into the configured `.bib` path
- Readwise account sign-in and first sync
- AnkiConnect availability during the first flashcard sync
- Templater's device-local `Trigger Templater on new file creation` toggle
- any OS-level scheduled tasks that launch apps or reminders

The local policy and plugin-specific runbook now live in [[08 Automation/Integration Policy]], [[08 Automation/Plugin Runbook]], and [[08 Automation/Review Workflow]].

## Diagram policy

The local presentation config is in [[08 Automation/daily-paper-config.yaml]] and the human-readable diagram rules are in [[08 Automation/Diagram Workflow]]. The workflow now requires at least one embedded primary diagram per paper note, preferring original paper figures when they are locally available and otherwise using faithful local SVG reconstructions.
