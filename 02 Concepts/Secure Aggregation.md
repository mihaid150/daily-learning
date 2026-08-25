---
type: concept
kg_schema: 1
status: seed
review_priority: medium
tags:
  - federated-learning
  - privacy
requires:
  - "[[Federated Learning]]"
related_to:
  - "[[Hierarchical Federated Learning]]"
---

# Definition

Secure aggregation hides individual client updates while still allowing an aggregated update to be computed.

# Why it matters

It addresses privacy leakage risks that remain even when raw training data never leaves the client.

# Where it appears

- [[P002 - FedAvg]]
- [[Hierarchical Federated Learning]]

# Misconceptions

- Federated learning alone is not equivalent to secure aggregation.

# Related papers

- [[P002 - FedAvg]]

# Related concepts

- [[Federated Learning]]
- [[Client Drift]]

# Open questions

- What extra latency or coordination cost appears when secure aggregation is added in hierarchical systems?
