---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - federated-learning
  - optimization
requires:
  - "[[Federated Learning]]"
addressed_by:
  - "[[FedProx]]"
related_to:
  - "[[Non-IID Data]]"
  - "[[Hierarchical Federated Learning]]"
---

# Definition

Client drift describes the tendency of local client updates to move in inconsistent directions under heterogeneous data.

FedProx limits drift indirectly by penalizing distance from the round's global model. Later methods such as SCAFFOLD estimate and correct drift directions more explicitly.

# Why it matters

It is one of the main conceptual bridges between [[FedAvg]] and [[FedProx]].

# Where it appears

- [[P002 - FedAvg]]
- [[P003 - FedProx]]
- [[Hierarchical Federated Learning]]

# Misconceptions

- More local steps can improve communication efficiency while also worsening drift.
- Distance from the global model is a useful control signal, but it is not the same as directly estimating gradient bias.

# Related papers

- [[P002 - FedAvg]]
- [[P003 - FedProx]]

# Related concepts

- [[Federated Learning]]
- [[Non-IID Data]]

# Open questions

- Which mitigation strategy best fits a hierarchical cloud-fog-edge setup?
