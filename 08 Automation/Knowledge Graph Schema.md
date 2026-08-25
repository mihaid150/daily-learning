# Strongly Typed Knowledge Graph Schema

This vault uses an explicit, evidence-aware graph. Markdown notes are nodes; typed frontmatter links are directed edges; ordinary body links remain useful narrative links.

## Node types

| `type` | Folder | Meaning |
| --- | --- | --- |
| `paper` | `01 Papers` | Primary scientific paper |
| `concept` | `02 Concepts` | Reusable idea or distinction |
| `architecture` | `03 Architectures` | Model or system architecture |
| `method` | `04 Methods` | Algorithm, mechanism, or procedure |
| `dataset-metric` | `05 Datasets and Metrics` | Dataset, benchmark, or measurement |
| `research-idea` | `06 Research Ideas` | Question, hypothesis, or experiment |
| `index` | dashboards and README files | Navigation artifact excluded from knowledge views |

Every knowledge node uses `kg_schema: 1`. The filename is the stable Obsidian node identity; paper notes also retain their `P###` identifier.

## Typed edge vocabulary

| Edge | Direction | Inverse shown by Breadcrumbs | Use only when |
| --- | --- | --- | --- |
| `requires` | dependent → prerequisite | `required_by` | understanding or using A materially depends on B |
| `introduces` | source → introduced node | `introduced_by` | the source makes the method, architecture, or concept a principal contribution |
| `extends` | later node → earlier node | `extended_by` | the later work explicitly builds on the earlier work |
| `addresses` | solution → problem/concept | `addressed_by` | the solution directly targets that failure or gap |
| `uses` | consumer → component | `used_by` | the node operationally uses the linked concept, method, or architecture |
| `motivates` | evidence/problem → idea | `motivated_by` | the source creates a concrete reason for the later question or experiment |
| `contrasts_with` | node ↔ node | same relation | a meaningful comparison or opposition is documented |
| `related_to` | node ↔ node | same relation | a useful relation exists but a stronger edge is not justified |

## Evidence rules

- Prefer the strongest justified edge, not the largest number of edges.
- Do not use `introduces` merely because a paper discusses an older idea.
- Do not use `extends` for learning-order transitions that are not research extensions.
- Keep scientific relations in frontmatter and explain non-obvious relations in the note body.
- Breadcrumbs may derive inverse edges; the inverse does not need to be duplicated in every note.
- Smart Connections suggestions are hypotheses until Mihai or Codex confirms and writes an explicit typed edge.
- The daily automation must update typed edges when it adds a paper or reusable concept.

## No-query interaction

Use [[Knowledge Graph Dashboard]] and [[Knowledge Graph.base]]. The Base provides point-and-click views, filters, sorting, grouping, and search. Use the native Graph for spatial structure, Breadcrumbs for directed edge types, and Smart Connections for semantic suggestions.
