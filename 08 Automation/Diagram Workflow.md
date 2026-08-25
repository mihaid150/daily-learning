# Diagram Workflow

This vault now treats paper diagrams as first-class teaching assets rather than optional decoration.

## Rendering strategy

Use this order for each paper:

1. Download or open the paper from its official proceedings, publisher, or arXiv page and inspect the rendered PDF.
2. Crop the authors' original architecture, algorithm, or result figure into `99 Assets/Diagrams/P###/` and cite the primary PDF beside it.
3. If the official figure cannot be downloaded, add a direct hyperlink to its primary-source page or PDF location.
4. Add a faithful local SVG reconstruction only when the original has no useful teaching figure or when a supplemental view is genuinely helpful.
5. Use an Excalidraw working draft in `99 Assets/Excalidraw/` only as an intermediate design aid.
6. Use LaTeX math blocks for equations and tensor shapes.

Do not default to generic Mermaid diagrams for architecture-heavy papers. They are acceptable only for a small supporting concept flow, not as the main paper figure.

## Why not rely on full LaTeX diagrams

Obsidian renders math well, but plain Obsidian does not natively render full TikZ figure workflows. For reconstructed figures, SVG is the safest format because it:

- displays directly in notes;
- stays local;
- remains editable;
- can represent paper figures much more faithfully than Mermaid.

## Per-paper requirements

Each paper note should contain:

- at least one primary embedded figure or architecture diagram;
- a short caption;
- provenance stating `cropped original` or `reconstructed`;
- a hyperlink to the primary paper or official figure source;
- a brief explanation of why the figure matters.

Never infer a caption from appearance alone. Read the paper caption and surrounding text, then visually inspect the final crop at full resolution. Generic web diagrams are not acceptable substitutes for a paper figure.

Use Excalidraw as the drafting surface when a reconstruction is necessary, but keep the final embedded teaching asset in `99 Assets/Diagrams/` so the canonical note remains portable and explicit about provenance.

## Asset layout

```text
99 Assets/
└── Diagrams/
    └── P001/
        ├── P001-fig01-original-architecture.png
        └── P001-fig02-reconstructed-detail.svg
```

## Future automation expectation

When a daily note is generated automatically, the generator should:

1. create the paper note;
2. create the paper-specific diagram folder if missing;
3. inspect the primary PDF and attach an original figure asset when available;
4. mark provenance clearly;
5. visually verify the crop and its caption;
6. use a primary-source hyperlink if extraction is unavailable; and
7. refuse to mark the note complete if the `Figures and Diagrams` section is empty or its provenance is missing.
