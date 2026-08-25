---
type: method
kg_schema: 1
status: seed
review_priority: medium
tags:
  - distributed-systems
  - mutual-exclusion
  - coordination
requires:
  - "[[Lamport Logical Clock]]"
introduced_by:
  - "[[P006 - Lamport Clocks]]"
related_to:
  - "[[State Machine Replication]]"
---

# Definition

Lamport distributed mutual exclusion is the timestamp-ordered request-queue algorithm used in the 1978 paper to demonstrate how a causal-consistent total order can coordinate one shared resource without a central scheduler.

# Mechanism

Each process broadcasts timestamped request and release messages, maintains a local request queue ordered by `(logical timestamp, process identity)`, and acknowledges requests. A process enters the critical section only when its request is first locally and it has evidence from every other process that no earlier request is still unknown.

# Assumptions

The simplified paper algorithm assumes a fixed process set, reliable eventual delivery, FIFO delivery between each pair, direct communication between every pair, and no failures. Sequence numbers and acknowledgments can relax ordering/delivery assumptions, but the paper's construction still requires active participation from every process.

# Evidence and papers

Introduced as the principal synchronization example in [[P006 - Lamport Clocks]], [pages 561-562](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=4).

# Failure modes

- One failed or unreachable process can block progress.
- The all-to-all design costs approximately `3(N-1)` messages per successful critical-section use under the basic request/acknowledgment/release pattern; this count is a derived implementation observation, not a paper benchmark.
- Total order ensures consistent arbitration but does not itself provide fault tolerance.

# Related nodes

- [[Lamport Logical Clock]]
- [[State Machine Replication]]
- [[Distributed Event Ordering]]

