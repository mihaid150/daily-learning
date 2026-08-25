---
type: method
kg_schema: 1
status: active
introduced_by:
  - "[[P010 - Client-Edge-Cloud Hierarchical Federated Learning]]"
extends:
  - "[[FedAvg]]"
uses:
  - "[[Hierarchical Federated Learning]]"
related_to:
  - "[[Non-IID Data]]"
---

# HierFAVG

HierFAVG extends federated averaging with two aggregation intervals. Clients perform `kappa_1` local steps before regional edge aggregation; after `kappa_2` regional aggregations, edge models are aggregated at the cloud. Cloud communication therefore occurs every `kappa_1 * kappa_2` local steps.

The two clocks control different divergence and communication costs. Frequent regional averaging can reduce client drift cheaply, while infrequent cloud averaging saves WAN traffic but permits regional models to diverge when edge-level data distributions differ.
