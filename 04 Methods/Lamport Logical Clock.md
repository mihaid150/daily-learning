---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - distributed-systems
  - logical-time
  - causality
requires:
  - "[[Happened-Before Relation]]"
introduced_by:
  - "[[P006 - Lamport Clocks]]"
addresses:
  - "[[Distributed Event Ordering]]"
used_by:
  - "[[State Machine Replication]]"
  - "[[Lamport Distributed Mutual Exclusion]]"
---

# Definition

A Lamport logical clock assigns scalar timestamps to distributed events so that causal precedence implies timestamp precedence:

$$
a \rightarrow b \implies C(a)<C(b).
$$

# Algorithm

A standard integer implementation of the paper's rules is:

1. increment the local counter before each local event;
2. attach the current counter to every sent message; and
3. on receipt of timestamp `T_m`, set the local clock to `max(local, T_m) + 1` before recording the receive event.

Events can be totally ordered using `(timestamp, process_id)` lexicographically.

# Why it matters

The method produces a total order consistent with causal order without requiring synchronized physical clocks. It is small enough to attach to messages and supports deterministic distributed queues and [[State Machine Replication]].

# Evidence and papers

Introduced by [[P006 - Lamport Clocks]]. Rules IR1 and IR2 and the Clock Condition appear on [page 560](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=3).

# Failure modes and boundaries

- The converse is false: `C(a)<C(b)` does not prove `a -> b`.
- Timestamps impose arbitrary order on concurrent events.
- Out-of-band causal links remain invisible unless added to the system.
- Integer overflow, process-ID reuse, persistence, and restart behavior need explicit implementation policies.

# Related nodes

- [[Happened-Before Relation]]
- [[Distributed Event Ordering]]
- [[State Machine Replication]]
- [[Lamport Distributed Mutual Exclusion]]

