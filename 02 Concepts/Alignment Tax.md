---
type: concept
kg_schema: 1
status: seed
review_priority: medium
tags:
  - alignment
  - capability-regression
  - post-training
addressed_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
  - "[[Pretraining Mix]]"
related_to:
  - "[[KL Regularization]]"
---

# Definition

An alignment tax is a regression in capabilities or task performance introduced while changing a model's behavior to better match a desired objective.

# Why it matters

[[P008 - InstructGPT]] observed regressions on public NLP evaluations during PPO fine-tuning. Its PPO-ptx variant mixed pretraining gradients into policy optimization and mitigated, but did not fully eliminate, these regressions.

# Evidence and papers

The paper discusses regressions on SQuAD, DROP, HellaSwag, and translation and evaluates [[Pretraining Mix]] as a mitigation; see [Sections 4.2 and 5.4](https://arxiv.org/pdf/2203.02155#page=14).

# Misconceptions

- Lower alignment tax does not prove full alignment.
- Preserving benchmark scores does not guarantee preservation of every capability.
- More KL regularization alone did not fully recover the reported regressions.

# Related nodes

- [[Pretraining Mix]]
- [[KL Regularization]]
- [[P008 - InstructGPT]]

