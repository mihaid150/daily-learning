---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - reinforcement-learning
  - sequential-decision-making
  - markov-property
required_by:
  - "[[P007 - Q-Learning]]"
  - "[[Q-Learning]]"
related_to:
  - "[[Bellman Optimality Equation]]"
---

# Definition

A Markov decision process (MDP) models sequential control with states, actions, transition probabilities, rewards, and usually a discount factor. The Markov property says that, conditioned on the current state and action, the next-state and reward distribution does not depend on the earlier history.

# Formal components

For a finite discounted MDP, use `(X, A, P, R, gamma)`:

- `X`: finite state set;
- `A`: finite action set;
- `P_xy[a]`: probability of moving from `x` to `y` after action `a`;
- `R_x(a)`: expected immediate reward; and
- `0 < gamma < 1`: future-reward discount.

# Why it matters

An MDP is the environment model behind tabular [[Q-Learning]]. If the state omits information that predicts future dynamics or rewards, the process is not Markov with respect to that representation and the classical convergence result need not apply.

# Evidence and papers

[[P007 - Q-Learning]] assumes a discrete finite controlled Markov process; see [the original paper, pages 280-281](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=2).

# Related nodes

- [[Bellman Optimality Equation]]
- [[Q-Learning]]
- [[P007 - Q-Learning]]

