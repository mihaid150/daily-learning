---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - attention
  - transformer
requires:
  - "[[Self-Attention]]"
---

# Definition

Multi-head attention runs several attention projections in parallel so different relationships can be modeled at once.

# Why it matters

It is part of the core design of [[Transformer]] and the first paper note.

# Where it appears

- [[P001 - Attention Is All You Need]]
- [[Transformer]]

# Misconceptions

- More heads do not automatically mean more understanding. The heads still need useful learned projections.

# Related papers

- [[P001 - Attention Is All You Need]]

# Related concepts

- [[Self-Attention]]
- [[Positional Encoding]]

# Open questions

- How should head count be traded against compute in edge settings?
