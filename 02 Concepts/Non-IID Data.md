---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - federated-learning
  - data-heterogeneity
motivates:
  - "[[Client Drift]]"
related_to:
  - "[[FedAvg]]"
  - "[[FedProx]]"
---

# Definition

Non-IID data means client data distributions differ from one another instead of following the same distribution.

# Why it matters

It is one of the core difficulties behind federated optimization and client drift.

# Where it appears

- [[P002 - FedAvg]]
- [[P003 - FedProx]]

# Misconceptions

- Non-IID data and unbalanced data are not the same thing.

# Related papers

- [[P002 - FedAvg]]
- [[P003 - FedProx]]

# Related concepts

- [[Federated Learning]]
- [[Client Drift]]

# Open questions

- Which heterogeneity measures are most useful for your future experiments?
