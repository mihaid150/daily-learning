# Plugin Runbook

## Installed vault plugins

- Dataview (`dataview`)
- Templater (`templater-obsidian`)
- Tasks (`obsidian-tasks-plugin`)
- Excalidraw (`obsidian-excalidraw-plugin`)
- Zotero Integration (`obsidian-zotero-desktop-connector`)
- Citations (`obsidian-citation-plugin`)
- Readwise Official (`readwise-official`)
- Flashcards (`flashcards-obsidian`)
- Breadcrumbs (`breadcrumbs`, pinned to `4.5.0` for Obsidian `1.9.14` compatibility)
- Smart Connections (`smart-connections`, `4.5.3`)

## Vault paths now assigned

- Zotero Better BibTeX export: `08 Automation/Exports/Zotero/daily-ml-literature.bib`
- Zotero/Citations inbox: `09 Inbox/Zotero Literature Notes`
- Readwise inbox: `09 Inbox/Readwise`
- Flashcard source area: `10 Flashcards`
- Excalidraw working area: `99 Assets/Excalidraw`
- Templater folder: `90 Templates/Templater`

## What is already configured locally

- Plugin binaries are installed under `.obsidian/plugins/`.
- The community plugin list is enabled in `.obsidian/community-plugins.json`.
- Plugin `data.json` files are set for Templater, Tasks, Citations, Zotero Integration, Readwise, and Flashcards.
- Dataview dashboards and Tasks query notes are in `00 Dashboard/`.
- The core Bases dashboard is in [[00 Dashboard/Knowledge Graph Dashboard|Knowledge Graph Dashboard]] and does not require writing Dataview queries.
- Breadcrumbs recognizes the typed graph fields defined in [[Knowledge Graph Schema]], including inverse directions such as `requires` and `required_by`.
- Smart Connections is installed with its local-first default embedding workflow; suggestions remain candidates until Mihai verifies the relationship.

## Manual app-side steps still required

1. In Zotero Better BibTeX, create a kept-updated export to `08 Automation/Exports/Zotero/daily-ml-literature.bib`.
2. In Obsidian Templater on this device, enable `Trigger Templater on new file creation` if you want folder templates to auto-apply. That toggle is device-local by design.
3. In Readwise Official, sign in and keep the sync cadence on manual until the first export looks correct in `09 Inbox/Readwise`.
4. In Anki, run Anki with AnkiConnect available before the first sync. Flashcards keeps `ankiConnectPermission` false so the plugin asks explicitly on first use.
5. In Zotero Integration, verify Zotero is running and Better BibTeX is responding on the default connector port.
6. Restart Obsidian once so Breadcrumbs and Smart Connections are loaded. Then run **Breadcrumbs: Rebuild graph** once.
7. Open the Smart Connections pane and allow its first local index to finish before judging related-note results.

## Knowledge-graph plugin roles

- **Core Graph** shows the complete topology with the configured type colors, arrows, no attachments, and existing files only.
- **Bases** is the no-code query surface: select a saved view, search, filter, sort, group, and hide or show columns from the toolbar.
- **Breadcrumbs** answers relationship-aware questions such as prerequisites, descendants, extensions, and problem-solution links through its Matrix and Tree views.
- **Smart Connections** finds semantically similar notes that explicit links may have missed through its Connections view. Treat these as hypotheses to inspect, not automatically proven graph edges. In the installed release, the older Lookup feature has moved to a separate plugin and is not part of this vault stack.

Because the installed Obsidian version is `1.9.14`, Breadcrumbs is intentionally pinned to `4.5.0`. Upgrade Obsidian before upgrading Breadcrumbs to a release whose manifest requires a newer Obsidian version.

## Workflow rule

Imported material from Zotero, Citations, and Readwise lands in `09 Inbox/` first. Distill durable notes into `01 Papers/`, `02 Concepts/`, `03 Architectures/`, or `04 Methods/` instead of treating inbox material as canonical.
