---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - federated-learning
  - distributed-optimization
  - heterogeneity
requires:
  - "[[Federated Learning]]"
extends:
  - "[[FedAvg]]"
addresses:
  - "[[Client Drift]]"
introduced_by:
  - "[[P003 - FedProx]]"
related_to:
  - "[[Non-IID Data]]"
  - "[[Hierarchical Federated Learning]]"
---

# FedProx

FedProx is the heterogeneity-aware follow-up studied in [[P003 - FedProx]].

## Core idea

Allow variable amounts of client work and add a proximal term to stabilize local optimization under heterogeneous client conditions:

`F_k(w) + (mu/2)||w-w_t||^2`

The penalty acts as a soft tether to the current global model. `mu=0` removes the tether; very large `mu` can make local progress too conservative.

## Operational distinction

FedProx with `mu=0` and partial updates is not identical to a FedAvg system that drops incomplete clients. The proximal coefficient and the straggler policy are separate levers.

## Related concepts

- [[Federated Learning]]
- [[Non-IID Data]]
- [[Client Drift]]
