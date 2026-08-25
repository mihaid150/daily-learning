---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - distributed-systems
  - ordering
  - concurrency
addressed_by:
  - "[[Lamport Logical Clock]]"
related_to:
  - "[[Cloud-Fog-Edge Architecture]]"
  - "[[State Machine Replication]]"
---

# Definition

Distributed event ordering is the problem of deciding which events must precede others when processes execute independently and communicate through delayed messages. A distributed execution generally determines a causal partial order, not one unique physical-time order.

# Core distinction

- A **partial order** leaves causally unrelated events incomparable.
- A **total order** places every pair in some order, including concurrent pairs.
- A useful total order must extend, rather than contradict, the causal partial order.

# Why it matters

Replicated logs, distributed locks, databases, workflow engines, telemetry pipelines, and [[State Machine Replication]] need consistent decisions about event order. Physical timestamps alone do not automatically reveal causality, especially under clock skew, network delay, and out-of-band interactions.

# Evidence and papers

[[P006 - Lamport Clocks]] formalizes causal order through the [[Happened-Before Relation]] and addresses consistent total ordering using [[Lamport Logical Clock]]. Primary source: [Lamport 1978](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf).

# Misconceptions

- Message arrival order at one coordinator is not necessarily causal order.
- A total order adds arbitrary decisions between concurrent events; it does not discover an objective order that the execution never contained.
- A wall-clock timestamp is not automatically a causal timestamp.

# Related nodes

- [[Happened-Before Relation]]
- [[Lamport Logical Clock]]
- [[State Machine Replication]]
- [[Cloud-Fog-Edge Architecture]]

