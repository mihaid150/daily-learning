---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - federated-learning
  - distributed-systems
related_to:
  - "[[Cloud-Fog-Edge Architecture]]"
required_by:
  - "[[FedAvg]]"
  - "[[FedProx]]"
  - "[[Hierarchical Federated Learning]]"
---

# Definition

Federated learning trains a shared model across distributed clients while keeping raw data local.

# Why it matters

It anchors the next stage of the learning path starting with [[P002 - FedAvg]].

# Where it appears

- [[P002 - FedAvg]]
- [[P003 - FedProx]]
- [[Hierarchical Federated Learning]]

# Misconceptions

- Local data staying on-device does not eliminate privacy or leakage risks by itself.

# Related papers

- [[P002 - FedAvg]]
- [[P003 - FedProx]]

# Related concepts

- [[Non-IID Data]]
- [[Client Drift]]
- [[Secure Aggregation]]

# Open questions

- Which forms of heterogeneity matter most in your target cloud-fog-edge settings?
