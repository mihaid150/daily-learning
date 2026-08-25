---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - regularization
  - distribution-shift
  - language-models
used_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
  - "[[Reinforcement Learning from Human Feedback]]"
related_to:
  - "[[Reward Modeling]]"
  - "[[Alignment Tax]]"
  - "[[Proximal Policy Optimization]]"
---

# Definition

KL regularization penalizes divergence between a learned policy and a reference policy using Kullback-Leibler divergence or an equivalent log-probability-ratio reward.

# Role in InstructGPT

The PPO reward includes a per-token penalty relative to the SFT policy. This discourages the optimized model from moving too far from behavior supported by demonstrations and reduces reward-model over-optimization.

# Tradeoff

- Too little KL pressure permits large policy drift and reward hacking.
- Too much KL pressure prevents meaningful improvement.
- The paper found that increasing KL alone did not fully repair public-benchmark regressions; [[Pretraining Mix]] was more effective.

# Evidence and papers

Used in Equation 2 of [[P008 - InstructGPT]] with default coefficient `beta = 0.02`; see [Section 3.5 and Appendix C.4](https://arxiv.org/pdf/2203.02155#page=8).

# Related nodes

- [[Reward Modeling]]
- [[Proximal Policy Optimization]]
- [[Pretraining Mix]]
- [[P008 - InstructGPT]]

