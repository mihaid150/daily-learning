# Review Workflow

## Daily cycle

Two daily lessons are generated through the first two eligible Codex task interactions for which `Today's Lesson.md` has fewer than two completed slots for the current `Europe/Bucharest` date. Each interaction produces exactly one full paper lesson.

After each paper session:

1. Distill the lesson into the paper note.
2. Add or verify the primary figure.
3. Update the dashboard current paper and queue if needed.
4. Fill or revise the three review checkpoints.

## Weekly cycle

Default weekly review time is `Sunday 18:00`.

During the weekly review:

1. Run `Validate-Vault.ps1`.
2. Update the weekly review note from the template.
3. Record strongest topics, recurring misconceptions, and queue decisions.
4. Decide whether any seeded concepts should become full reusable notes.

## Monthly cycle

Default monthly review time is the `last day of the month at 19:00`.

During the monthly review:

1. Summarize what changed in your understanding.
2. Record workflow friction, not just content gaps.
3. Adjust templates, queue policy, or integrations only when the problem repeats.

## Paper review offsets

The default spaced review offsets are:

- Day 1
- Day 7
- Day 30

Store those checkpoints in each paper note under `# Review schedule`.

## Local maintenance commands

Create a new queued paper note:

```powershell
powershell -ExecutionPolicy Bypass -File ".\08 Automation\New-PaperNote.ps1" -Id P004 -Title "Paper Title"
```

Validate the current vault structure:

```powershell
powershell -ExecutionPolicy Bypass -File ".\08 Automation\Validate-Vault.ps1"
```

## Scheduling rule

Keep the schedule in `daily-paper-config.yaml` as the single local source of truth. If you later create OS-level reminders or scheduled tasks, point them at the scripts in `08 Automation/` and update the config when the cadence changes.
