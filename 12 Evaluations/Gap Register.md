---
type: evaluation-gap-register
status: active
created: 2026-07-19
updated: 2026-08-18
---

# Gap Register

Record only evidence-backed gaps. Do not infer a persistent weakness from one ambiguous response.

## Active gaps

| ID | First seen | Last seen | Type | Severity | Curriculum track | Affected papers/nodes | Evidence | Remediation | Reassessment | Status |
|---|---|---|---|---|---|---|---|---|---|---|
| GAP-001 | 2026-07-19 | 2026-07-19 | Conceptual | Moderate | Federated and hierarchical learning | [[P003 - FedProx]], [[Client Drift]] | Two-label/many-epoch divergence attributed mainly to overfitting or a local optimum rather than disagreement-driven client drift | Counterexample contrasting local overfitting with globally harmful drift; predict behavior across `mu` regimes | EV002, 2026-07-21 | candidate |
| GAP-002 | 2026-07-19 | 2026-07-19 | Experimental | Moderate | Federated and hierarchical learning | [[P003 - FedProx]] | Proposed lowering deadlines to distinguish partial-update inclusion from proximal restraint, changing both participation and optimization | Construct and interpret a controlled 2x2 inclusion-by-`mu` ablation | EV002, 2026-07-21 | candidate |
| GAP-003 | 2026-07-19 | 2026-07-19 | Assumption | Moderate | Federated and hierarchical learning | [[P003 - FedProx]], update privacy | Treated update-derived adaptation as unlikely to leak sensitive information because raw data are not directly exposed | Explain update leakage and choose aggregated, clipped, or privacy-preserving adaptation signals | Next privacy-aware FL or EV006; probe briefly in EV002 | candidate |
| GAP-004 | 2026-07-19 | 2026-07-19 | Conceptual | Moderate | Sequence models, inference, and ML systems | [[P004 - FlashAttention]], online softmax | Named maximum and denominator but did not explain rescaling and merging old/new block statistics | Work a numerical two-block online-softmax merge and derive the exact merge equations | EV003 or earlier targeted review | candidate |
| GAP-005 | 2026-07-19 | 2026-07-19 | Conceptual | Moderate | Sequence models, inference, and ML systems | [[P004 - FlashAttention]], [[GPU Memory Hierarchy]] | Interpreted the paper's single-GPU more-FLOPs/lower-time result as slow-GPU synchronization | Diagnose compute-bound versus memory-bound cases from FLOPs, HBM bytes, bandwidth, and runtime | EV003, 2026-07-24 | candidate |
| GAP-006 | 2026-07-19 | 2026-07-19 | Comparison | Moderate | Sequence models, inference, and ML systems | [[P004 - FlashAttention]], exact and sparse attention | Incorrect correctness/quality ordering and assumed latency follows memory ranking | Build a comparison across semantics, auxiliary memory, arithmetic, kernel support, latency, and quality risk | EV003 or earlier targeted review | candidate |
| GAP-007 | 2026-07-19 | 2026-07-19 | Experimental | Moderate | Sequence models, inference, and ML systems | [[P004 - FlashAttention]], distributed communication | Resource-scaling proposal does not isolate kernel gains from network gains | Design a 2x2 experiment holding distributed configuration or kernel constant | EV003, 2026-07-24 | candidate |
| GAP-008 | 2026-07-19 | 2026-07-19 | Transfer | Moderate | Constrained edge and cloud-fog-edge | [[P004 - FlashAttention]], hardware-correlated participation | Responded to the fairness-bias requirement with consumed power | Trace hardware attribute to availability, participation, data representation, and group performance | EV006; briefly probe in EV003 | candidate |
| GAP-009 | 2026-07-19 | 2026-07-19 | Conceptual | Moderate | Sequence models, inference, and ML systems | [[P001 - Attention Is All You Need]], [[Multi-Head Attention]] | Mixed `d_model=512` with per-head `d_k=d_v=64`, producing incorrect `QK^T` and head-output shapes | Independently trace single-head and concatenated multi-head tensor shapes | EV003 or earlier targeted review | candidate |
| GAP-010 | 2026-07-19 | 2026-07-19 | Conceptual | Low | Sequence models, inference, and ML systems | [[P001 - Attention Is All You Need]], attention semantics | Mapped query/key/value directly to cloud/fog/edge physical roles instead of learned representation projections | Rebuild the analogy using queries, keys, and values emitted by node representations | EV003, 2026-07-24 | candidate |
| GAP-011 | 2026-07-19 | 2026-07-19 | Assumption | Moderate | Sequence models, inference, and ML systems | [[P001 - Attention Is All You Need]], drift and energy measurement | Used attention-score change as drift definition and CPU frequency as energy estimate | Select direct distribution/error and joule/power/thermal measurements; retain proxies only as auxiliary signals | EV003 or EV006 | candidate |
| GAP-012 | 2026-07-19 | 2026-07-19 | Conceptual | Moderate | Federated and hierarchical learning | [[P002 - FedAvg]], [[Non-IID Data]], [[Client Drift]] | Used unbalanced-data terminology for equal-size clients with different label distributions | Contrast sample-count imbalance with distribution heterogeneity and predict client drift | EV002, 2026-07-21 | candidate |
| GAP-013 | 2026-07-19 | 2026-07-19 | Assumption | Moderate | Federated and hierarchical learning | [[P002 - FedAvg]], [[Hierarchical Federated Learning]] | Assumed hierarchy necessarily increases practical latency and direct federation has greater statistical heterogeneity | Compare local inference and global synchronization latency under explicit WAN/LAN conditions | EV002, 2026-07-21 | candidate |
| GAP-014 | 2026-07-19 | 2026-07-19 | Experimental | Moderate | Federated and hierarchical learning | [[P002 - FedAvg]] | Omitted deployment metrics and poisoning defense and did not provide concrete initial hyperparameters | Complete a metrics matrix, poisoning safeguard, and justified initial `C/E/B/eta` values | EV002, 2026-07-21 | candidate |
| GAP-015 | 2026-08-18 | 2026-08-18 | Conceptual precision | Moderate | Sequence models, inference, and ML systems | [[P005 - Mamba]], [[Mamba]], [[Selective State Space Model]], [[Self-Attention]] | Q1 conflated raw length with independent-fact load; Q2 associated routing with attention but could not yet identify exact retrieval/copy/comparison/binding as the operational criterion | Compare equal-length sequences with different fact counts, then classify tasks by whether particular earlier items must be retrieved, copied, compared, or bound | Next P005 attention-versus-state response | active |
| GAP-016 | 2026-08-18 | 2026-08-18 | Evidence and experimental | Moderate | Sequence models, inference, and ML systems | [[P005 - Mamba]], [[GPU Memory Hierarchy]] | Q3 substituted retrieval semantics for a measured crossover and asserted an unsupported GPU-to-NPU-to-CPU difficulty ordering despite P005 evaluating only an A100 GPU | Define equal-latency/equal-energy points and run a matched-quality sweep across device, length, batch, model size, precision, and kernel support using direct latency, power, energy, memory, and thermal measurements | Next P005 systems/deployment response or constrained-device evaluation | candidate |
| GAP-017 | 2026-08-18 | 2026-08-18 | Assumption and deployment | Moderate | Sequence models, inference, and ML systems | [[P005 - Mamba]], [[Mamba]], [[Selective State Space Model]] | Q4 emphasized state size and selective retention but treated documents, users, sessions, and sensor episodes as continuous streams, omitting boundary isolation, authorization, expiry, and explicit reset policies | Classify boundaries as hard reset, authorized continuation, or separate explicit memory; add identity isolation, TTL/versioning, and episode semantics | Next P005 state-lifecycle or deployment response | candidate |

## Resolved gaps

| ID | Resolution date | Evidence of resolution | Related evaluation |
|---|---|---|---|

## Severity

- **Low:** imprecision that does not change the main conclusion.
- **Moderate:** limits reliable explanation or bounded application.
- **High:** causes invalid comparison, design, experiment, or evidence claim.
- **Critical:** would produce unsafe, fundamentally misleading, or irrecoverable research or deployment decisions.

## Status values

- candidate — observed once; needs confirmation;
- active — confirmed or consequential;
- remediating — revision is underway;
- reassess — ready for a new task in a different format;
- resolved — demonstrated under transfer, not merely acknowledged;
- accepted-limit — currently outside curriculum scope.
