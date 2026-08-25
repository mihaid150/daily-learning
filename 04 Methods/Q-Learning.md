---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - temporal-difference
  - model-free-control
requires:
  - "[[Markov Decision Process]]"
  - "[[Temporal-Difference Learning]]"
  - "[[Bellman Optimality Equation]]"
used_by:
  - "[[P007 - Q-Learning]]"
uses:
  - "[[Off-Policy Learning]]"
related_to:
  - "[[Exploration-Exploitation Tradeoff]]"
---

# Definition

Q-learning is a model-free temporal-difference control method that estimates the optimal action-value function directly from sampled transitions.

# Update

For transition `(x, a, r, y)`:

$$
Q(x,a)\leftarrow Q(x,a)+\alpha\left[r+\gamma\max_bQ(y,b)-Q(x,a)\right].
$$

The bracketed quantity is the TD error. A greedy policy chooses an action in `argmax_a Q(x,a)`.

# Why it matters

The update avoids first estimating a transition/reward model. It can learn from exploratory behavior because the target evaluates the greedy successor action independently of which action the behavior selects next.

# Evidence and papers

[[P007 - Q-Learning]] presents the tabular rule and proves its convergence under explicit conditions; see [pages 281-282](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=3).

# Failure modes and boundaries

- A large table is infeasible for high-dimensional or continuous state-action spaces.
- Insufficient exploration leaves some entries unsupported.
- Constant learning rates do not satisfy the paper's diminishing-step convergence condition.
- Function approximation, nonstationarity, partial observability, and multi-agent interaction fall outside the theorem.
- The maximum over noisy estimates can introduce positive bias, later addressed by [Double Q-learning](https://papers.nips.cc/paper_files/paper/2010/hash/091d584fced301b442654dd8c23b3fc9-Abstract.html).

# Related nodes

- [[Markov Decision Process]]
- [[Temporal-Difference Learning]]
- [[Bellman Optimality Equation]]
- [[Off-Policy Learning]]
- [[Exploration-Exploitation Tradeoff]]
- [[Q-Learning Convergence]]
- [[P007 - Q-Learning]]
