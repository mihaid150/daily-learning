---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - bootstrapping
  - prediction-error
required_by:
  - "[[P007 - Q-Learning]]"
  - "[[Q-Learning]]"
related_to:
  - "[[Bellman Optimality Equation]]"
---

# Definition

Temporal-difference (TD) learning updates an estimate from the difference between a one-step reward-plus-next-estimate target and the current estimate. It learns online and bootstraps: the target contains another learned estimate rather than waiting for a complete return.

# Core pattern

$$
\text{estimate}\leftarrow\text{estimate}+\alpha\bigl(\text{reward}+\gamma\,\text{next estimate}-\text{estimate}\bigr).
$$

# Why it matters

[[Q-Learning]] is a TD control method: its next estimate is the largest current action value in the successor state. TD learning reduces the delay between experience and update, but its moving target creates stability questions, especially with function approximation.

# Evidence and papers

[[P007 - Q-Learning]] explicitly relates its update to Sutton's TD method and uses the immediate reward plus an estimated successor value; see [page 279](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=1) and [page 281](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=3). The preceding primary paper is [Sutton (1988)](https://doi.org/10.1007/BF00115009).

# Related nodes

- [[Bellman Optimality Equation]]
- [[Q-Learning]]
- [[P007 - Q-Learning]]

