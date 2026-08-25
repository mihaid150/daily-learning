# Integration Policy

## Minimum viable stack

- Zotero is required.
- Obsidian is required.
- Readwise is optional and disabled by default.
- Anki is optional and manual by default.

## Selected plugin stack

This vault is configured around:

- Dataview for dashboards and review tables
- Templater for dynamic note creation
- Tasks for cross-vault workflow actions
- Excalidraw for diagram drafting
- Zotero Integration for note and annotation import
- Citations for bibliography-driven literature notes and citation insertion
- Readwise Official for highlight inbox sync
- Flashcards for Anki-facing note syntax
- Bases for interactive, no-code knowledge-graph tables and saved views
- Breadcrumbs for explicit typed-edge traversal
- Smart Connections for local semantic discovery

## Zotero contract

Zotero owns:

- the paper PDF
- bibliographic metadata
- citation identity
- annotation capture

Obsidian paper notes should only mirror the metadata needed for navigation and study:

- `title`
- `authors`
- `year`
- `venue`
- `doi`
- `zotero_key`

Use Zotero collections for long queues and topical overlap. Keep the Obsidian visible queue short.

## Readwise policy

Readwise is only justified when highlights come from multiple reading surfaces and you want resurfacing outside Zotero.

If enabled:

- treat Readwise as an inbox, not as the master paper index
- sync highlights into a dedicated area or an import workflow, then curate them into real notes
- avoid creating duplicate paper notes from Readwise exports

## Anki policy

Anki is for durable recall, not for whole-paper summaries.

Promote content into Anki only when it is:

- atomic
- stable
- useful to recall without context

Good candidates are equations, definitions, distinctions, and common failure modes. Architectural reasoning stays in Obsidian.

## Knowledge-graph integration policy

The durable graph is strongly typed. Folder placement and the `type` property define node classes; only the relation vocabulary in [[Knowledge Graph Schema]] defines semantic edges.

- Core Graph owns topology and visual exploration.
- Bases owns interactive filtering, grouping, sorting, and review queues.
- Breadcrumbs owns traversal of declared typed relations and their configured inverse directions.
- Smart Connections proposes semantic neighbors but does not automatically write canonical links.
- Dataview remains available for existing reports, but normal graph exploration must not require Mihai to write queries.

## Obsidian plugin policy

Core plugins are enough for the current baseline. If you install community plugins later, keep one plugin per job where possible:

- one template executor
- one Zotero import bridge
- one dashboard query layer
- one typed relationship layer
- one semantic discovery layer
- one flashcard export path

Do not install overlapping plugins just because they are available. Each added plugin must have a clear ownership boundary in the workflow.

## Metadata mapping rule

External integrations may populate metadata, but the local paper note remains the final editable record. If an import conflicts with the note structure, keep the vault schema and adjust the importer, not the other way around.
