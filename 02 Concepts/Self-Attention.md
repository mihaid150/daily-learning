---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - attention
  - transformer
related_to:
  - "[[Quadratic Attention Complexity]]"
---

# Definition

Self-attention lets each token build its representation by weighting other tokens in the same sequence.

# Why it matters

It replaces recurrence as the main mechanism for relating sequence elements in [[P001 - Attention Is All You Need]].

# Where it appears

- [[P001 - Attention Is All You Need]]
- [[Transformer]]

# Misconceptions

- Do not treat it as only a similarity lookup. It is also the main routing mechanism for contextual information.

# Related papers

- [[P001 - Attention Is All You Need]]

# Related concepts

- [[Multi-Head Attention]]
- [[Positional Encoding]]
- [[Quadratic Attention Complexity]]

# Open questions

- Which efficient variants preserve most of the original behavior?
