# DailyLearning project instructions

## Two-slot daily lesson gate

At the beginning of every Codex task whose workspace is this vault, perform this lightweight gate before expensive research or unrelated edits:

1. Determine the current calendar date in `Europe/Bucharest` as `YYYY-MM-DD`.
2. Read only the frontmatter of `00 Dashboard/Today's Lesson.md`.
3. The daily target is two papers, delivered as two separate task runs with exactly one paper per run.
4. Derive the next slot:
   - If `date` differs from today, the next slot is `1` and today's completed count is `0`.
   - If `date` equals today and `completed_count` is `0` or `1`, the next slot is `completed_count + 1`.
   - If `date` equals today and `completed_count` is `2`, do not generate another paper. Continue with the user's request normally.
5. If the user explicitly asks to skip or defer today's lesson, honor that instruction, continue with their request, and do not change the recorded date, count, or slots.
6. If a slot is due, inspect `08 Automation/daily-lesson-run.lock.md`:
   - A lock for today's same slot younger than six hours means another generation is active. Do not start a duplicate; tell the user and continue with any compatible part of their request.
   - A lock older than six hours is stale and may be replaced.
7. Before research, create the lock with the Bucharest date, slot number, and start time.
8. Execute the complete workflow in:
   - `08 Automation/Daily Lesson Delivery Standard.md`
   - `08 Automation/daily-paper-config.yaml`
   - `08 Automation/Diagram Workflow.md`
   - `08 Automation/Knowledge Graph Schema.md`
   - `08 Automation/Vault Standards.md`
9. Create exactly one non-repeated paper lesson for the due slot, all synchronized vault artifacts, and the full 19-section lesson in the task response. Do not reveal assessment answers before Mihai responds.
10. Run `08 Automation/Validate-Vault.ps1`. Only after it passes:
    - set `date` to the current Bucharest date;
    - set `daily_target: 2`;
    - increment `completed_count` by exactly one;
    - write the paper and lesson links into `paper_1`/`lesson_1` or `paper_2`/`lesson_2`;
    - keep `current_paper` and `lesson_note` pointing to the most recently completed slot;
    - update the readable slot list and embeds in `Today's Lesson.md`;
    - remove the lock.
11. If generation fails or is interrupted, leave the lock in place and report the failure. Never increment the count or fill a slot prematurely.

This is an interaction-triggered gate, not a background schedule. Opening the app alone does not run it. The first two eligible tasks in this project each deliver one paper; later tasks that day do not generate papers.
