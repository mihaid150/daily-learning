---
type: concept
kg_schema: 1
status: seed
review_priority: medium
tags:
  - complexity
  - transformer
related_to:
  - "[[Self-Attention]]"
motivates:
  - "[[Potential Experiments]]"
---

# Definition

Standard self-attention scales quadratically with sequence length because every token can attend to every other token.

# Why it matters

This is the main computational limitation flagged in the transcript lesson for [[P001 - Attention Is All You Need]].

# Where it appears

- [[P001 - Attention Is All You Need]]

# Misconceptions

- Parallelism does not remove the total cost of dense attention.

# Related papers

- [[P001 - Attention Is All You Need]]

# Related concepts

- [[Self-Attention]]
- [[Cloud-Fog-Edge Architecture]]

# Open questions

- Which efficient attention methods are the best fit for edge or fog constraints?
