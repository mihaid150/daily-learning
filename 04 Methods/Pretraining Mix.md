---
type: method
kg_schema: 1
status: seed
review_priority: medium
tags:
  - language-models
  - post-training
  - capability-retention
used_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
addresses:
  - "[[Alignment Tax]]"
related_to:
  - "[[KL Regularization]]"
---

# Definition

Pretraining mix adds gradients from the original pretraining distribution during post-training so the model continues practicing broad language-model capabilities while optimizing a narrower alignment objective.

# Role in InstructGPT

PPO-ptx accumulates PPO gradients with gradients from pretraining examples. The paper used eight times as many pretraining examples as RL episodes and multiplied pretraining gradients by a coefficient of 27.8.

# Why it matters

The method mitigated regressions on several public NLP datasets more effectively than merely increasing the KL coefficient, although it did not eliminate every regression and could reintroduce undesirable behavior present in pretraining data.

# Evidence and papers

Used by [[P008 - InstructGPT]] to address [[Alignment Tax]]; see [Appendix C.4](https://arxiv.org/pdf/2203.02155#page=42) and the paper's limitations.

# Related nodes

- [[Alignment Tax]]
- [[KL Regularization]]
- [[InstructGPT]]
- [[P008 - InstructGPT]]

