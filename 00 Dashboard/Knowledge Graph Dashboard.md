---
type: index
status: active
---

# Knowledge Graph Dashboard

This is the no-query interface for exploring the learning graph.

## Interactive knowledge explorer

Open [[Knowledge Graph.base]] for the full-screen interface, or use the embedded view below.

![[Knowledge Graph.base]]

Use the view selector at the upper left to switch among:

- **All knowledge** — every typed node, grouped by type
- **Papers** — paper progression and scientific relations
- **Concepts** — prerequisites, relations, and review priority
- **Architectures and methods** — implementation structure and algorithm lineage
- **Dependency explorer** — prerequisites and the nodes that depend on them
- **Scientific lineage** — introductions, extensions, and their inverse directions
- **Problem and solution** — challenges, methods that address them, and design composition
- **Research frontier** — hypotheses and experiments with their motivation
- **Needs review** — seed or high-priority knowledge
- **Bridge nodes** — nodes with multiple incoming and outgoing connections
- **Orphans** — disconnected notes that need linking, merging, or removal

The toolbar provides point-and-click **Search**, **Filter**, **Sort**, **Group**, and property selection. You do not need to write Dataview or YAML queries.

## Color legend

- 🔴 Papers — `#E57373`
- 🔵 Concepts — `#64B5F6`
- 🟠 Architectures — `#FFB74D`
- 🟢 Methods — `#81C784`
- 🟣 Datasets and metrics — `#BA68C8`
- 🩷 Research ideas — `#F06292`

## Three graph modes

### Explicit structure

Open the native **Graph view**. It is preconfigured to show only the six knowledge folders, with arrows, original files only, no attachments, and colors by node type.

### Typed relationships

After restarting Obsidian, use Breadcrumbs from the command palette:

- **Breadcrumbs: Open Matrix View** to see relations grouped by edge type.
- **Breadcrumbs: Open Tree View** to traverse directed relationships.
- Rebuild the Breadcrumbs graph after large automated imports.

The edge vocabulary is defined in [[Knowledge Graph Schema]].

### Semantic discovery

Open a note, then use **Smart Connections: Open: Connections view** or its ribbon icon to see semantically related notes and excerpts. Use **Open: Random note from connections** for serendipitous review. Semantic matches are suggestions; convert only verified relationships into explicit typed edges.

## Suggested research workflow

1. Start with **Needs review** and choose one weak foundational node.
2. Open its Local Graph at depth 2.
3. Inspect Breadcrumbs relations to distinguish `requires`, `extends`, `addresses`, and `uses`.
4. Use Smart Connections to surface a candidate connection that explicit links missed.
5. Verify the candidate against paper evidence before adding an edge.
6. Move the resulting question or experiment into **Research frontier**.
