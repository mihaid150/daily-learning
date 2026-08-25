---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - human-feedback
  - alignment
uses:
  - "[[Supervised Fine-Tuning]]"
  - "[[Reward Modeling]]"
  - "[[Proximal Policy Optimization]]"
  - "[[KL Regularization]]"
used_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
related_to:
  - "[[Instruction Following]]"
---

# Definition

Reinforcement learning from human feedback (RLHF) converts human demonstrations or preferences into a signal for improving a learned policy.

# InstructGPT pipeline

1. train an initial policy on demonstrations;
2. learn a reward model from ranked model outputs; and
3. optimize the policy against that proxy reward while constraining policy drift.

# Why it matters

RLHF can optimize qualities that are difficult to express with automatic metrics. It also introduces a sociotechnical dependency: the learned objective reflects the selected labelers, instructions, prompt distribution, and reward-model errors.

# Evidence and papers

[[P008 - InstructGPT]] applies earlier preference-learning work such as [Christiano et al. (2017)](https://arxiv.org/abs/1706.03741) and [Stiennon et al. (2020)](https://arxiv.org/abs/2009.01325) to broad instruction following.

# Related nodes

- [[Supervised Fine-Tuning]]
- [[Reward Modeling]]
- [[Proximal Policy Optimization]]
- [[KL Regularization]]
- [[Instruction Following]]
- [[InstructGPT]]
- [[P008 - InstructGPT]]

