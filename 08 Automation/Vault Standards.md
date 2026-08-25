# Vault Standards

## System boundaries

- ChatGPT is the teaching workspace, not the permanent database.
- Zotero owns PDFs, bibliographic metadata, and citation identifiers.
- Obsidian owns distilled understanding, links, reviews, and diagrams used for learning.
- Readwise is optional and should remain an inbox, not the canonical paper library.
- Anki is optional and should contain only mature, atomic recall items.

## Folder contract

- `00 Dashboard/` is for navigation only.
- `01 Papers/` contains one canonical note per paper.
- `09 Inbox/` contains imported notes and highlights that still need distillation.
- `10 Flashcards/` contains deliberate Anki-facing source notes or grouped card material.
- `11 Daily Lessons/` contains one self-contained, presentation-oriented lesson for every delivered paper.
- `02 Concepts/`, `03 Architectures/`, and `04 Methods/` contain reusable notes that survive beyond a single paper.
- `05 Datasets and Metrics/` stores reusable benchmark and measurement references.
- `06 Research Ideas/` stores open questions, hypotheses, and experiment directions.
- `07 Reviews/` stores weekly and monthly synthesis notes.
- `08 Automation/` stores policies, config, and local scripts.
- `90 Templates/` stores all note templates.
- `99 Assets/` stores diagrams and attachments only.
- `99 Assets/Excalidraw/` is for diagram drafts, not final canonical figures.

## Naming rules

- Paper IDs use `P###`.
- Paper note filenames use `P### - Title.md`.
- Review filenames use `Weekly Review ###` and `Monthly Review YYYY-MM`.
- Diagram folders use `99 Assets/Diagrams/P###`.
- Diagram filenames start with the paper ID, for example `P001-fig01-primary.svg`.

## Paper note contract

Queued notes are allowed to stay lightweight, but they must include:

- valid frontmatter with `id`, `title`, `status`, `paper_type`, and `topics`
- `# Central idea`
- `# Context`
- `# Connections`

Active or studied notes must include the full paper structure from `daily-paper-config.yaml`, including:

- the required section headings
- at least one embedded primary diagram
- provenance for the primary diagram
- review checkpoints

## Daily lesson contract

- Every delivered paper has exactly one corresponding file in `11 Daily Lessons/`.
- Lesson filenames use `P### - <Short Title> - Lesson.md`.
- The lesson is self-contained and readable in Obsidian Reading view; it must not consist only of an embed or path.
- Its facts, equations, results, citations, and limitations must agree with the canonical note in `01 Papers/`.
- The initial lesson ends with assessment questions and does not reveal the answer key.

## Concept and review note contract

- Create a concept note only when the idea is reusable across multiple papers or clearly needs separate revision.
- Weekly reviews should synthesize papers, misconceptions, queue decisions, and next actions.
- Monthly reviews should summarize progress, recurring blockers, and any workflow changes.

## Link discipline

- Use wiki links for papers, concepts, methods, and architectures.
- Prefer linking to an existing reusable note instead of repeating the same explanation across papers.
- Do not create a new note for every passing mention; keep the graph intentional.
- Every durable node under `01 Papers` through `06 Research Ideas` uses `kg_schema: 1` and one allowed `type` from [[Knowledge Graph Schema]].
- Use a specific typed relation when the evidence supports it; use `related_to` when a stronger claim would be uncertain.
- Treat Smart Connections recommendations as discovery prompts. Promote one to a typed edge only after checking the notes or primary literature.
- Keep typed links resolvable to existing notes so the graph does not accumulate phantom nodes.

## Diagram and asset rules

- Follow [[Diagram Workflow]] for figure provenance and asset layout.
- Do not mark a reconstructed figure as original.
- Keep paper-specific assets inside the paper's diagram folder.
- Keep generic attachments out of paper notes unless they help multiple notes.

## Completion rule

A paper is not operationally complete until:

- the paper note has the required sections for its status
- the primary figure exists and is embedded
- the dashboard and queue reflect its status
- its typed knowledge-graph links are present and evidence-appropriate
- the next review dates are filled in
- `00 Dashboard/Today's Lesson.md` records a daily target of two and increments its completed count only after each individual slot validates successfully
