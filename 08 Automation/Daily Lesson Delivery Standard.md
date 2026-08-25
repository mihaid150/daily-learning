# Daily Lesson Delivery Standard

This note is the readable source of truth for how each scheduled Daily ML Paper Learning run is delivered.

## Two-slot interaction execution

There is no recurring background schedule. At the beginning of a Codex task in this project, the root `AGENTS.md` checks the Bucharest date and the `completed_count` in `00 Dashboard/Today's Lesson.md`.

- The daily target is two papers.
- Each task run produces at most one paper and one complete lesson; never combine both daily papers into one shortened response.
- If the date differs, the first eligible task produces slot 1.
- If the date matches and `completed_count: 1`, the next eligible task produces slot 2.
- If the date matches and `completed_count: 2`, continue with the user's request without generating a paper.
- Before research, acquire `08 Automation/daily-lesson-run.lock.md` for the specific date and slot. A matching lock younger than six hours means another run is active; an older lock may be replaced as stale.
- Update the date, count, relevant slot links, latest-paper links, readable slot list, and embeds only after all three artifacts for that slot are complete and validation passes.
- Remove the lock after successful validation. Leave it in place after a failed or interrupted run so repeated checks do not create duplicate work immediately.
- Later tasks follow the same small date-and-count check, preventing a third paper without polling while the app is idle.
- Opening Codex alone does not trigger the gate. Mihai must open the DailyLearning project and send or continue a task.

## Three synchronized artifacts

Every run produces all three artifacts from the same verified research:

1. **Canonical paper note — durable knowledge base**
   - One canonical `P###` note under `01 Papers`.
   - Full metadata, citations, equations, results, limitations, links, diagram, questions, review dates, and progress updates.
   - Uses [[90 Templates/Paper Note Template|Paper Note Template]].
2. **Daily lesson file — readable archive**
   - One self-contained presentation note under `11 Daily Lessons`.
   - Filename: `P### - <Short Title> - Lesson.md`.
   - Contains the full teaching lesson rather than only an embed or link.
   - Can be read in Obsidian or named directly in a later Codex task.
3. **Codex output — classroom presentation**
   - The full readable 19-section lesson appears in the scheduled run's final response.
   - Uses [[90 Templates/Daily Lesson Conversation Template|Daily Lesson Conversation Template]].
   - A file link alone is never an acceptable daily delivery.

The canonical note, lesson file, and rendered Codex lesson must agree on facts, results, equations, and citations. The lesson file and Codex response should use presentation-oriented prose; the canonical note may contain more metadata and wiki links.

The canonical paper note must also follow [[Knowledge Graph Schema]]: set `type: paper`, set `kg_schema: 1`, and connect only evidence-supported typed relations to existing paper, concept, architecture, method, dataset/metric, or research-idea notes. Create a reusable node only when it will support learning beyond one passing mention.

## Required 19-section presentation

1. Paper identification and why it matters
2. Prerequisites and key concepts
3. Historical and technical context
4. Problem addressed
5. Challenges identified
6. Related literature and remaining gap
7. Proposed solution
8. Architecture and system design
9. Algorithms, equations, or mechanisms
10. Implementation and experimental setup
11. Datasets, baselines, and evaluation metrics
12. Results and what they actually demonstrate
13. Limitations, failure modes, assumptions, and edge cases
14. Conclusions and practical implications
15. Connections and research-area evolution
16. Compact glossary
17. Five learning questions of increasing difficulty
18. One applied design or reasoning exercise
19. Self-assessment rubric and answer-before-feedback prompt

## Teaching behavior

- Teach unfamiliar concepts before relying on them.
- Prefer primary sources and cite claims where they appear.
- Label **authors' claim**, **evidence**, and **tutor interpretation** distinctly.
- Never invent implementation details, results, baselines, or metrics.
- Use tables only when they improve comparisons.
- Use a diagram when architecture or flow would otherwise be harder to understand.
- Revisit weak concepts found in prior assessment notes.
- Use the existing graph to select relevant prerequisites and cross-domain connections, while distinguishing explicit evidence-backed edges from Smart Connections suggestions.
- Stop after the questions and rubric. Do not reveal model answers until Mihai responds.

## After Mihai answers any assessment

Treat every answer review as an evaluation event under [[Evaluation Framework]], even when it happens in an unrelated or later Codex task. After providing feedback and before ending the task:

1. create a compact or full note in `12 Evaluations`;
2. update [[Evaluation Results Ledger]] and [[Gap Register]];
3. link the evidence from the assessed paper and lesson;
4. record mastery changes, remediation, and a reassessment trigger; and
5. apply the result to future lesson explanations, review questions, exercises, and paper selection through [[Curriculum Feedback Protocol]].

Do not score untested dimensions, and do not treat reading a correction as proof that a gap is resolved.

## Quality bar derived from the reference lessons

The lesson must be a teaching module, not an extended abstract. In addition to the 19 required sections, every full lesson must include:

- explicit learning objectives near the beginning;
- at least one worked numerical, tensor-shape, dimensional, or mechanism example;
- one concrete deployment or design example connected to Mihai's interests;
- enough experimental detail to understand the comparison, including meaningful hyperparameters when the paper reports them;
- a clear explanation of what the main controls or hyperparameters change and where they can fail;
- separate statements for supported conclusions and tempting claims the evidence does not support; and
- substantive connections to earlier and later primary literature.

Length is determined by explanatory need, not a fixed word count. A terse section checklist is not `full` presentation status.

## Figure-source policy

For every architecture-heavy or result-driven lesson:

1. Inspect the original paper or official proceedings PDF first.
2. Prefer a legible crop of the authors' original architecture, algorithm, or result figure and store it under the paper-specific diagram folder.
3. Cite and hyperlink the primary paper next to the figure, state whether the asset is a cropped original or a reconstruction, and verify the caption against the rendered page.
4. If an official figure cannot be downloaded safely, link directly to the figure's primary-source page or PDF location in the lesson. Do not substitute an unrelated web image.
5. Use a local reconstruction only when the paper has no suitable figure or when a second teaching view materially clarifies the original. Label it prominently as reconstructed.

Original figures provide evidence and fidelity; reconstructions are explanatory supplements. Neither should be presented without source and provenance.

## How to read the lesson in Obsidian

1. Open [[00 Dashboard/Today's Lesson|Today's Lesson]] from the Learning Dashboard, or browse [[11 Daily Lessons/README|Daily Lessons]].
2. Use **Reading view** for the presentation layout. In Obsidian, `Ctrl+E` toggles Reading view and editing view.
3. Use the outline pane to jump among the numbered sections.
4. Open the canonical paper link when you want properties, backlinks, review tasks, or editable notes.

## Continuing in another Codex task

The daily automation runs as its own task. You may answer directly there or start a new task in the same DailyLearning project. For a new task, use:

> Read `00 Dashboard/Today's Lesson.md` and its current canonical paper note. I am answering the assessment for that paper. Do not select a new paper. Evaluate my answers, explain misconceptions, update the paper's assessment fields, and schedule the concepts I need to revisit.

Because the vault is shared, the new task can recover the lesson, current paper, prior progression, and review state without copying the previous conversation. The daily lesson file is intentionally self-contained so it can also be attached or quoted elsewhere.
