---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - policy-gradient
  - policy-optimization
requires:
  - "[[Policy Gradient]]"
used_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
  - "[[Reinforcement Learning from Human Feedback]]"
contrasts_with:
  - "[[Q-Learning]]"
related_to:
  - "[[KL Regularization]]"
---

# Definition

Proximal Policy Optimization (PPO) is a policy-gradient method that limits destructive policy changes using a clipped surrogate objective while reusing each sampled batch for minibatch optimization.

# Why it matters

In [[P008 - InstructGPT]], PPO increases scores from a learned reward model. The policy is a language model, token generation is its action sequence, and each prompt-response episode ends with a learned scalar reward plus a per-token KL penalty.

# Evidence and papers

Introduced in [Schulman et al. (2017)](https://arxiv.org/abs/1707.06347) and used in Step 3 of [[P008 - InstructGPT]].

# Failure modes

- Large policy changes can destabilize learning.
- A strong optimizer can exploit reward-model errors.
- Small clipped updates do not guarantee that the learned objective is correct.

# Related nodes

- [[Policy Gradient]]
- [[KL Regularization]]
- [[Q-Learning]]
- [[Reinforcement Learning from Human Feedback]]
- [[P008 - InstructGPT]]

