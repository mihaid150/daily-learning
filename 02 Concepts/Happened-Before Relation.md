---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - distributed-systems
  - causality
  - partial-order
introduced_by:
  - "[[P006 - Lamport Clocks]]"
related_to:
  - "[[Distributed Event Ordering]]"
---

# Definition

The happened-before relation, written `a -> b`, is the smallest strict relation satisfying:

1. if `a` precedes `b` in the same process, then `a -> b`;
2. if `a` sends a message and `b` receives that message, then `a -> b`; and
3. if `a -> b` and `b -> c`, then `a -> c`.

If neither `a -> b` nor `b -> a`, the events are concurrent.

# Why it matters

The relation captures causal reachability using only events visible to the distributed system. It separates necessary order from arbitrary physical-looking placement in a trace diagram.

# Evidence and papers

Introduced by [[P006 - Lamport Clocks]] as an irreflexive partial order over distributed events. See [page 559 of the original paper](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=2).

# Misconceptions

- `a -> b` does not mean merely that a wall clock displayed a smaller number at `a`.
- Concurrent does not mean simultaneous; it means neither event can causally affect the other within the observed execution.
- A scalar Lamport timestamp preserves happened-before in one direction, but cannot reconstruct it exactly.

# Related nodes

- [[Distributed Event Ordering]]
- [[Lamport Logical Clock]]
- [[P006 - Lamport Clocks]]

