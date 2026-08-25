---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - dynamic-programming
  - optimal-control
required_by:
  - "[[Q-Learning]]"
related_to:
  - "[[P007 - Q-Learning]]"
  - "[[Markov Decision Process]]"
---

# Definition

The Bellman optimality equation expresses an optimal long-term value recursively: act now, receive an immediate reward, then behave optimally from the successor state.

# Action-value form

$$
Q^*(x,a)=R_x(a)+\gamma\sum_y P_{xy}[a]\max_b Q^*(y,b).
$$

The optimal state value is `V*(x)=max_a Q*(x,a)`, and a greedy action with respect to `Q*` belongs to an optimal policy.

# Why it matters

[[Q-Learning]] replaces the unknown expectation in this equation with observed transitions and repeatedly moves its table entries toward sampled Bellman-optimality targets.

# Evidence and papers

The controlled-Markov-process and optimal-value equations used by [[P007 - Q-Learning]] appear on [pages 280-281 of the original paper](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=2).

# Related nodes

- [[Markov Decision Process]]
- [[Q-Learning]]
- [[P007 - Q-Learning]]

