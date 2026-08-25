---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - convergence
  - stochastic-approximation
requires:
  - "[[Q-Learning]]"
  - "[[Markov Decision Process]]"
addressed_by:
  - "[[P007 - Q-Learning]]"
---

# Definition

Q-learning convergence is the almost-sure limit claim that every tabular estimate `Q_n(x,a)` approaches the optimal action value `Q*(x,a)` as experience grows without bound.

# Conditions in the 1992 theorem

- finite discrete state and action sets;
- a controlled Markov process;
- bounded rewards;
- discounted return with `0 < gamma < 1` in the main theorem;
- repeated sampling of every state-action pair; and
- per-pair learning rates whose sums diverge while their squared sums converge.

# Why it matters

The theorem is a conditional asymptotic guarantee. It is not a finite-sample bound, a guarantee for neural networks, or evidence that practical exploration will be safe or fast.

# Evidence and papers

Addressed in detail by [[P007 - Q-Learning]]; see the theorem and action-replay construction on [page 282](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=4).

# Related nodes

- [[Q-Learning]]
- [[Markov Decision Process]]
- [[P007 - Q-Learning]]

