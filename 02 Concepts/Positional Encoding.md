---
type: concept
kg_schema: 1
status: seed
review_priority: medium
tags:
  - transformer
  - sequence-order
used_by:
  - "[[Transformer]]"
---

# Definition

Positional encoding injects token order into a model that otherwise processes tokens without recurrence or convolution.

# Why it matters

Without it, the model would not distinguish sequences that have the same tokens in different orders.

# Where it appears

- [[P001 - Attention Is All You Need]]
- [[Transformer]]

# Misconceptions

- It is not optional in the original architecture. Order must be represented somehow.

# Related papers

- [[P001 - Attention Is All You Need]]

# Related concepts

- [[Self-Attention]]

# Open questions

- Which positional strategies transfer best to long-context and edge deployment?
