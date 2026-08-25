---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - language-models
  - alignment
  - post-training
addressed_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
related_to:
  - "[[Reinforcement Learning from Human Feedback]]"
---

# Definition

Instruction following is the ability of a model to infer a user's intended task from natural-language instructions or examples and produce an appropriate response.

# Why it matters

Next-token pretraining learns the distribution of text, not the separate objective “satisfy the user's request helpfully and safely.” [[P008 - InstructGPT]] treats this objective mismatch as a post-training problem.

# Evidence and papers

Addressed by [[P008 - InstructGPT]] using demonstrations, comparison judgments, reward modeling, and policy optimization. See the [NeurIPS paper](https://proceedings.neurips.cc/paper_files/paper/2022/hash/b1efde53be364a73914f58805a001731-Abstract.html).

# Boundaries

- Following an instruction does not imply factual correctness.
- User intent can be ambiguous or harmful.
- A labeler's inferred intent may differ from the original user's intent.

# Related nodes

- [[InstructGPT]]
- [[Reinforcement Learning from Human Feedback]]
- [[P008 - InstructGPT]]

