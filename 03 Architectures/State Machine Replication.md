---
type: architecture
kg_schema: 1
status: seed
review_priority: high
tags:
  - distributed-systems
  - replication
  - consistency
requires:
  - "[[Distributed Event Ordering]]"
uses:
  - "[[Lamport Logical Clock]]"
related_to:
  - "[[P006 - Lamport Clocks]]"
---

# Definition

State machine replication keeps multiple deterministic replicas consistent by making them execute the same commands in the same order from the same initial state.

# Mechanism

If a command set is `C`, state set is `S`, and transition function is `e: C x S -> S`, then replicas converge when they receive one common command sequence and apply `e` deterministically. Establishing that command sequence is a distributed ordering and agreement problem.

# Why it matters

The pattern underlies replicated databases, coordination services, consensus-based logs, and fault-tolerant control planes. Logical ordering alone can make nonfaulty replicas consistent, but fault tolerance additionally requires agreement and progress mechanisms.

# Evidence and papers

[[P006 - Lamport Clocks]] explicitly generalizes its mutual-exclusion example into independent processes simulating the same state machine from the same timestamp-ordered commands. The paper also admits that this construction requires every process to participate and halts after a single failure [pages 561-562](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=4).

# Failure modes

- Different command orders cause replicas to diverge.
- Nondeterministic transitions can diverge even with identical order.
- Lamport's 1978 construction is not by itself a fault-tolerant consensus protocol.
- Failure detection and progress require timing or failure-model assumptions beyond logical clocks.

# Related nodes

- [[Distributed Event Ordering]]
- [[Lamport Logical Clock]]
- [[Lamport Distributed Mutual Exclusion]]

