---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - preference-learning
  - language-models
  - alignment
used_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
  - "[[Reinforcement Learning from Human Feedback]]"
related_to:
  - "[[Instruction Following]]"
---

# Definition

Reward modeling learns a scalar scoring function from human comparisons between candidate outputs. A higher score is trained to correspond to the output a labeler prefers.

# Pairwise objective

For preferred response `y_w` and less-preferred response `y_l`, the model maximizes the probability

$$
\sigma\left(r_\theta(x,y_w)-r_\theta(x,y_l)\right).
$$

# Why it matters

Human judgments become a reusable optimization signal, but the learned reward is only a proxy for the sampled labelers, instructions, interfaces, and prompt distribution. Optimization can exploit errors in that proxy.

# Evidence and papers

Used in Step 2 of [[P008 - InstructGPT]], which trains one 6B reward model from rankings of 4-9 outputs per prompt; see [Section 3.5](https://arxiv.org/pdf/2203.02155#page=8).

# Related nodes

- [[Reinforcement Learning from Human Feedback]]
- [[KL Regularization]]
- [[InstructGPT]]
- [[P008 - InstructGPT]]

