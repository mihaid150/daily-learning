---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - policy-optimization
  - gradients
required_by:
  - "[[Proximal Policy Optimization]]"
contrasts_with:
  - "[[Q-Learning]]"
---

# Definition

A policy-gradient method directly adjusts the parameters of a policy to increase expected reward. It estimates how changes in action probabilities affect return and follows that gradient.

# Why it matters

In language-model RLHF, the policy is the token-generating language model. [[Proximal Policy Optimization]] changes token probabilities while constraining the size of each policy update.

# Contrast

[[Q-Learning]] estimates optimal action values and derives a greedy policy. Policy-gradient methods optimize the policy distribution directly, which is more natural for extremely large token action sequences but introduces high-variance optimization and policy-drift concerns.

# Evidence and papers

PPO is a policy-gradient family introduced in [Schulman et al. (2017)](https://arxiv.org/abs/1707.06347) and used by [[P008 - InstructGPT]].

# Related nodes

- [[Proximal Policy Optimization]]
- [[Q-Learning]]
- [[P008 - InstructGPT]]

