---
type: evaluation-results-ledger
status: active
created: 2026-07-19
updated: 2026-08-18
---

# Evaluation Results Ledger

## Results

| Evaluation | Date | Scope | Strongest capability | Primary gap | Curriculum decision | Reassessment | Session note |
|---|---|---|---|---|---|---|---|
| EV-F-P001-2026-07-19 | 2026-07-19 backfill | [[P001 - Attention Is All You Need]] historical formative assessment | Parallelism, masking, and systems/privacy transfer | Per-head dimensions and measurement validity | Targeted revision; preserve EV003 synthesis | EV003 on 2026-07-24 or earlier shape check | [[EV-F-P001-2026-07-19 - Transformer Historical Assessment]] |
| EV-F-P002-2026-07-19 | 2026-07-19 backfill | [[P002 - FedAvg]] historical formative assessment | FedAvg tradeoff, privacy, hierarchy, and resilience | Non-IID terminology and conditional architecture analysis | Targeted revision; preserve EV002 comparison | EV002 on 2026-07-21 | [[EV-F-P002-2026-07-19 - FedAvg Historical Assessment]] |
| EV-F-P003-2026-07-19 | 2026-07-19 | [[P003 - FedProx]] formative lesson assessment | Cloud-fog-edge transfer and participation/fairness reasoning | Distinguishing client drift, proximal control, and clean ablations | Targeted revision; continue to planned comparison | EV002 on 2026-07-21 | [[EV-F-P003-2026-07-19 - FedProx Formative Assessment]] |
| EV-F-P004-2026-07-19 | 2026-07-19 | [[P004 - FlashAttention]] formative lesson assessment | Core I/O-aware motivation and recomputation tradeoff | Online-softmax exactness and controlled systems diagnosis | Targeted revision; preserve EV003 synthesis | EV003 on 2026-07-24 or earlier transfer check | [[EV-F-P004-2026-07-19 - FlashAttention Formative Assessment]] |
| EV-I-P005-2026-08-18-Q1 | 2026-08-18 | [[P005 - Mamba]] incremental Question 1 | Identified finite-state compression as the retrieval bottleneck | Distinguishing raw length from independent-fact load | Continue one-by-one evaluation; reinforce with [[P014 - Transformers are SSMs]] | Next P005 retrieval/state-capacity answer | [[EV-I-P005-2026-08-18-Q1 - Mamba Fixed-State Retrieval]] |
| EV-I-P005-2026-08-18-Q2 | 2026-08-18 | [[P005 - Mamba]] incremental Question 2 | Associated explicit token routing with attention | Identifying the task property and concrete cases requiring high-fidelity access | Continue one-by-one evaluation; practice retrieve/copy/compare/bind criterion | Next P005 attention-versus-state answer | [[EV-I-P005-2026-08-18-Q2 - Mamba Explicit Routing]] |
| EV-I-P005-2026-08-18-Q3 | 2026-08-18 | [[P005 - Mamba]] incremental Question 3 | Connected workload semantics and hardware utilization | Defining and measuring matched-quality latency/energy crossovers without unsupported hardware rankings | Continue one-by-one evaluation; require controlled device benchmark | Next P005 systems/deployment answer | [[EV-I-P005-2026-08-18-Q3 - Mamba Fog Hardware Crossover]] |
| EV-I-P005-2026-08-18-Q4 | 2026-08-18 | [[P005 - Mamba]] incremental Question 4 | Recognized selective retention and removal | Boundary-specific isolation, consent, expiry, and reset policies | Continue one-by-one evaluation; classify reset/continuation/explicit-memory boundaries | Next P005 state-lifecycle answer | [[EV-I-P005-2026-08-18-Q4 - Mamba State Boundaries]] |

## Mastery by cluster

| Cluster | Current evidence | Mastery state | Last evaluated | Next condition |
|---|---|---|---|---|
| Federated and hierarchical learning | P002 historical 16/20 plus P003 formative assessment: applied privacy, hierarchy, and fairness reasoning; terminology/mechanism gaps remain | Applied with targeted gaps | 2026-07-19 | Complete EV002 and reassess GAP-001 through GAP-003 and GAP-012 through GAP-014 |
| Sequence models, inference, and ML systems | P001/P004 evidence plus P005 Q1-Q4: identifies compression, routing, utilization, and retention factors; must operationalize retrieval load, hardware measurements, and boundary isolation | Applied with targeted gaps | 2026-08-18 | Continue incremental P005 assessment; reassess GAP-015 through GAP-017 with concrete routing, crossover, and lifecycle policies |
| RL, agents, and post-training | P007, P008 lessons; formal comparison pending | Unassessed | — | Complete EV004 |
| Distributed systems | P006 lesson; transfer pending | Unassessed | — | Complete EV005 |
| Constrained edge and cloud–fog–edge | Indirect coverage only | Unassessed | — | Complete EV006 and add a dedicated paper |
