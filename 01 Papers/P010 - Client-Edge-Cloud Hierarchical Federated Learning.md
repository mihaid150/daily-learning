---
id: P010
type: paper
kg_schema: 1
title: Client-Edge-Cloud Hierarchical Federated Learning
short_title: HierFAVG
authors:
  - Lumin Liu
  - Jun Zhang
  - S. H. Song
  - Khaled B. Letaief
year: 2019
venue: arXiv preprint
status: lesson-created
date_studied: 2026-07-20
delivery_mode: automatic-daily
difficulty: intermediate
score:
paper_type: foundational-hierarchical-federated-learning
topics:
  - federated-learning
  - hierarchical-federated-learning
  - edge-computing
  - non-iid-data
  - communication-efficiency
  - energy-efficiency
zotero_key:
doi:
arxiv_id: "1905.06641"
previous_paper: "[[P009 - Orca]]"
next_paper: "[[P011 - FlashAttention-2]]"
requires:
  - "[[Federated Learning]]"
  - "[[FedAvg]]"
  - "[[Non-IID Data]]"
introduces:
  - "[[HierFAVG]]"
uses:
  - "[[Hierarchical Federated Learning]]"
addresses:
  - "[[Client Drift]]"
extends:
  - "[[P002 - FedAvg]]"
related_to:
  - "[[P003 - FedProx]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P010/P010-fig01-reconstructed-hierfavg.svg"
review_1: 2026-07-21
review_2: 2026-07-27
review_3: 2026-08-19
---

# Central idea

## 1) Paper identification and why it matters

Lumin Liu, Jun Zhang, S. H. Song, and Khaled B. Letaief, **Client-Edge-Cloud Hierarchical Federated Learning** (2019). Primary sources: [arXiv record](https://arxiv.org/abs/1905.06641) and [paper PDF](https://arxiv.org/pdf/1905.06641).

Traditional FedAvg has one communication clock: clients train locally, then send models to a central server. HierFAVG introduces two clocks. Clients synchronize frequently with a nearby edge/fog server, while regional edge models synchronize less frequently with the cloud. The goal is to use cheap local communication to limit drift while reducing expensive WAN communication.

Why it matters now: previous assessments showed strong architectural intuition but uncertainty about whether hierarchy necessarily increases latency and where regional versus global anchoring belongs. This paper supplies a concrete algorithm and conditional answer: hierarchy helps when client-edge communication is cheap and regional aggregation prevents harmful divergence; it can hurt when regional data are highly different and cloud synchronization is too rare.

### Learning objectives

After this lesson, you should be able to explain the two aggregation intervals, calculate one hierarchical weighted average, distinguish client-edge from edge-cloud non-IIDness, and design a controlled comparison of direct and hierarchical FL.

# Context

## 2) Prerequisites and key concepts

- **Client:** device or site holding private training data.
- **Edge/fog server:** regional coordinator serving a subset of clients.
- **Cloud server:** coordinator combining regional models.
- **Local update:** one client gradient step.
- **`kappa_1`:** number of local updates between client-edge aggregations.
- **`kappa_2`:** number of edge aggregations between cloud aggregations.
- **Client-edge divergence:** disagreement among clients inside one region.
- **Edge-cloud divergence:** disagreement among regional objectives.

Example: with `kappa_1=5` and `kappa_2=4`, clients take five steps, synchronize at their fog, and repeat this four times. The cloud synchronizes after `5*4=20` local steps.

## 3) Historical and technical context

[[P002 - FedAvg]] reduced communication rounds by doing more local computation, but a single cloud can be distant and expensive to reach. Edge-only federation has cheap local links but sees fewer clients and less data diversity. The paper combines the two into a client-edge-cloud hierarchy and analyzes how the two synchronization frequencies affect deviation and convergence.

# Problem

## 4) Problem addressed

The global objective is a sample-weighted average of client objectives:

$$F(w)=\sum_{\ell=1}^{L}\sum_{i\in C^\ell}\frac{|D_i^\ell|}{|D|}F_i^\ell(w).$$

The system must minimize this objective without sending raw data to the cloud, while balancing local computation, short-range communication, expensive cloud communication, drift, wall-clock training time, and device energy.

## 5) Challenges identified

Two aggregation levels create two kinds of delay and two kinds of statistical disagreement. Increasing either interval saves communication, but lets models optimize different objectives for longer. The best values depend on link costs and on whether each fog region is representative of the global population.

# Research gap

## 6) Related literature and remaining gap

Cloud FedAvg offered global coverage but costly communication. Edge-only FedAvg offered proximity but limited population coverage. What was missing was a concrete three-tier averaging algorithm with convergence analysis and explicit guidance for choosing the two aggregation intervals.

# Proposed solution

## 7) Proposed solution

HierFAVG repeats three operations:

1. every client performs local gradient updates;
2. every `kappa_1` steps, each edge computes a sample-weighted regional average and redistributes it locally;
3. every `kappa_1*kappa_2` steps, the cloud computes a sample-weighted average of edge models and redistributes it globally.

This does not introduce a proximal penalty, privacy mechanism, asynchronous protocol, or Byzantine defense. It is hierarchical averaging.

# Architecture

## 8) Architecture and system design

![[99 Assets/Diagrams/P010/P010-fig01-reconstructed-hierfavg.svg]]

Caption: reconstructed teaching view of the two HierFAVG aggregation clocks. It is based on Figure 1, Figure 3, and Algorithm 1 of the [primary paper](https://arxiv.org/pdf/1905.06641), not an original paper figure.

The important distinction is that fog aggregation is not merely forwarding. It creates a regional model that repeatedly resets participating clients before the next cloud synchronization.

# Figures and Diagrams

The reconstructed two-clock diagram above is the primary teaching figure for this note. Its architecture, interval labels, and aggregation directions were checked against Figure 1, Figure 3, and Algorithm 1 of the [primary PDF](https://arxiv.org/pdf/1905.06641). It intentionally omits the paper's detailed convergence-bound notation so the system-level relationship remains readable.

# Core equations

## 9) Algorithms, equations, and worked examples

For edge `ell`, regional averaging is:

$$w^\ell=\sum_{i\in C^\ell}\frac{|D_i^\ell|}{|D^\ell|}w_i^\ell.$$

The cloud then combines edges by represented sample count:

$$w=\sum_{\ell=1}^{L}\frac{|D^\ell|}{|D|}w^\ell.$$

### Worked scalar example

Fog A has clients with 10 and 30 samples and models `2` and `4`:

$$w^A=\frac{10}{40}(2)+\frac{30}{40}(4)=3.5.$$

Fog B represents 60 samples with model `8`. The cloud average is:

$$w=\frac{40}{100}(3.5)+\frac{60}{100}(8)=6.2.$$

This equals direct sample-weighted averaging: `(10*2+30*4+60*8)/100=6.2`. The equivalence holds at that instant when weighting and model versions align. Multiple regional rounds introduce a different optimization trajectory.

### What the intervals mean

- Smaller `kappa_1`: frequent fog synchronization; less within-region drift, more local-link traffic.
- Larger `kappa_1`: fewer local messages; more client drift.
- Larger `kappa_2`: fewer cloud messages; more time for regional models to separate.
- If regional datasets are close to IID relative to one another, larger `kappa_2` may save WAN traffic with little convergence loss.

# Experimental setup

## 10) Implementation and experimental setup

The paper simulates 50 clients, five edge servers, and one cloud. It evaluates MNIST using a 21,840-parameter CNN and CIFAR-10 using a 5,852,170-parameter CNN. Both use mini-batch SGD with batch size 20. MNIST starts at learning rate 0.01 with 0.995 exponential decay; CIFAR-10 starts at 0.1 with 0.992 decay. The communication/energy model assumes homogeneous devices, 1 MHz client-edge bandwidth, fixed 0.5 W transmit power, and cloud latency ten times client-edge latency.

## 11) Datasets, baselines, and metrics

The principal baseline is cloud-based FL, represented by `kappa_2=1`. MNIST and CIFAR-10 are partitioned into IID and several non-IID patterns, including cases where clients are non-IID but their assignment makes aggregated edge datasets closer to IID, and cases where edges themselves remain non-IID. Metrics include test accuracy versus epochs/runtime, time to a target accuracy `T_alpha`, and client energy to that accuracy `E_alpha`.

# Results

## 12) Results and what they actually demonstrate

With the cloud interval fixed (`kappa_1*kappa_2=60` on MNIST), smaller `kappa_1` reached the target with fewer epochs: frequent cheap regional averaging controlled drift. When edge datasets were approximately IID, increasing `kappa_2` had little convergence cost. When edges were non-IID, increasing `kappa_2` slowed training.

For MNIST at target accuracy 0.85, edge-IID runtime fell from 385.9 s at `(60,1)` to 97.7 s at `(6,10)`, while energy was non-monotonic: 29.4 J, 21.9 J, 10.1 J, then 19 J. The fastest setting was not the lowest-energy setting. Under edge-NIID, runtime also fell in the simulated cost model, but energy improvements were smaller and reversed under overly frequent communication.

**Supported conclusion:** under the paper's simulated homogeneous devices and link model, intermediate aggregation can reduce expensive cloud communication and training time, and an intermediate frequency can reduce device energy.

**Not supported:** hierarchy is always faster, one interval pair transfers to production, raw-data locality guarantees privacy, or the method handles stragglers and failures.

# What the results demonstrate

- Frequent inexpensive regional aggregation can reduce optimization deviation while cloud communication frequency remains fixed.
- Edge-level data distribution determines how aggressively cloud communication can be reduced.
- Runtime and client energy can favor different interval pairs, so neither should be used as a proxy for the other.

# What the results do not demonstrate

- Universal superiority over direct FedAvg on real heterogeneous hardware.
- Robustness to missing, stale, malicious, or intermittently connected participants.
- Privacy of individual updates or fairness across regions.
- Optimal automatic selection of `kappa_1` and `kappa_2`.

# Limitations

## 13) Limitations, assumptions, and edge cases

- Devices and communication conditions are modeled as homogeneous.
- Results use MNIST/CIFAR-10 CNN simulations rather than deployed industrial traces.
- Synchronous aggregation assumes all required participants finish.
- Regional client assignments are fixed and disjoint.
- The paper does not provide secure aggregation, differential privacy, poisoning defense, personalization, or staleness-aware recovery.
- Large `kappa_2` can create regional specialization when fog populations differ.
- The theory gives qualitative interval guidance, not a universal optimizer for latency and energy.

# Assumptions

- Synchronous local, regional, and cloud aggregation rounds complete as modeled.
- Client groups are fixed, disjoint, and represented by correct sample weights.
- Clients and links follow the homogeneous compute and communication parameters used in simulation.
- Local objectives meet the smoothness/continuity and convex or non-convex conditions stated by the convergence analysis.
- Returned model updates are honest and numerically usable.

# My understanding

HierFAVG is best understood as FedAvg with two nested reset frequencies. The fog is valuable when it cheaply mixes clients often enough to stop regional training from fragmenting, while the cloud is valuable when it periodically mixes regions whose data and objectives differ. Physical hierarchy helps only when the statistical grouping and cost structure support those roles.

# Misconceptions corrected

- An additional aggregation tier does not prove greater end-to-end latency; local-link savings and fewer WAN transmissions may dominate.
- Hierarchical averaging does not automatically reduce statistical heterogeneity; client assignment determines regional distributions.
- The lowest runtime setting need not minimize energy.
- Keeping raw data local does not make model updates private.
- Fog aggregation is an optimization operation, not only message compression.

# Conclusions

## 14) Conclusions and practical implications

Hierarchical FL is not merely FedAvg with another server. It introduces a second optimization clock. Fog aggregation can cheaply restrain within-region divergence, while cloud aggregation restores global agreement. Choose both intervals jointly with the data topology and measured communication costs.

# Connections

## 15) Connections and evolution

- [[P002 - FedAvg]] supplies the averaging rule and local-computation tradeoff.
- [[P003 - FedProx]] adds proximal drift control and unequal local work; it could be applied within a hierarchy, but this paper does not analyze that combination.
- [[P006 - Lamport Clocks]] reminds us that production multi-tier systems need versioning and causal/staleness rules absent here.
- Later hierarchical FL research studies resource allocation, personalization, semi-asynchronous cloud aggregation, and privacy, separating problems that HierFAVG leaves open.

# Compact glossary

## 16) Compact glossary

- **HierFAVG:** FedAvg with regional and cloud aggregation clocks.
- **`kappa_1`:** local steps per regional aggregation.
- **`kappa_2`:** regional aggregations per cloud aggregation.
- **Edge-IID:** aggregated regional datasets are similar across edges.
- **Edge-NIID:** regional objectives differ materially.
- **Target-accuracy time:** wall-clock estimate needed to reach a chosen accuracy.
- **Non-monotonic energy:** more communication can first save energy by reducing computation, then cost energy when uploads become excessive.

# Open questions

- Can `kappa_1` and `kappa_2` be adapted from measured drift without overreacting to noise?
- How should clients be assigned to fogs when geography and data similarity conflict?
- How should partial, stale, or missing regional updates be incorporated?

# Applied relevance

For 200 industrial sites behind ten fog nodes, a practical design should measure each link separately. Local fault prediction may remain at fog level while model learning continues regionally during a WAN outage. Cloud reconciliation must then account for model version and the number of regional steps; blindly averaging stale and fresh fog models violates the clean synchronous assumptions.

# Assessment

## 17) Five learning questions

1. What do `kappa_1` and `kappa_2` control, and when does cloud aggregation occur?
2. Why can smaller `kappa_1` improve convergence even when `kappa_1*kappa_2` is fixed?
3. Using the worked example, explain why one instantaneous hierarchical average equals a direct weighted average but repeated hierarchical training need not follow the same trajectory.
4. Why can a larger `kappa_2` be relatively safe for edge-IID data but harmful for edge-NIID data?
5. Interpret the non-monotonic energy result without claiming that the fastest configuration must be the most energy efficient.

## 18) Applied design exercise

Design HierFAVG for 200 industrial sites and ten fog nodes. Specify client-to-fog assignment, initial `kappa_1/kappa_2`, separate local/global deadlines, versioning during WAN failure, sample/fairness weighting, privacy protection, and four metrics. Include a controlled experiment that holds the total cloud interval fixed while changing regional aggregation frequency.

## 19) Self-assessment rubric and answer-before-feedback prompt

Score 0-4 on: two-clock mechanism, weighted aggregation, non-IID reasoning, latency/energy evidence, and applied experimental design. `0-5` revisit prerequisites; `6-10` partial; `11-15` operational with gaps; `16-18` strong; `19-20` research-ready.

Answer before requesting feedback. State which conclusions come from the paper and which are deployment assumptions. Do not consult an answer key.

# Review schedule

- [ ] #task Review HierFAVG two-clock mechanism and worked average ⏳ 2026-07-21
- [ ] #task Compare P002, P003, and P010 assumptions ⏳ 2026-07-27
- [ ] #task Redesign the industrial hierarchy under staleness and privacy constraints ⏳ 2026-08-19
