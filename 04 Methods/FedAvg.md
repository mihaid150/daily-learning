---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - federated-learning
  - distributed-optimization
requires:
  - "[[Federated Learning]]"
introduced_by:
  - "[[P002 - FedAvg]]"
motivates:
  - "[[Client Drift]]"
extended_by:
  - "[[FedProx]]"
related_to:
  - "[[Non-IID Data]]"
  - "[[Secure Aggregation]]"
---

# FedAvg

FedAvg is the foundational federated optimization method queued as [[P002 - FedAvg]].

## Core idea

Perform multiple local optimization steps before weighted averaging to reduce communication rounds.

## Related concepts

- [[Federated Learning]]
- [[Non-IID Data]]
- [[Client Drift]]
- [[Secure Aggregation]]
