---
type: daily-lesson
paper_id: P010
canonical_note: "[[P010 - Client-Edge-Cloud Hierarchical Federated Learning]]"
date_delivered: 2026-07-20
daily_slot: 1
presentation_status: full
assessment_status: pending
---

# Daily ML Paper Learning — HierFAVG

> [!info] Lesson link
> This is the classroom copy of **Client-Edge-Cloud Hierarchical Federated Learning**. The canonical record is [[P010 - Client-Edge-Cloud Hierarchical Federated Learning]]. Primary sources: [arXiv](https://arxiv.org/abs/1905.06641) and [PDF](https://arxiv.org/pdf/1905.06641).

# Central idea

## 1) Paper identification and why it matters

Lumin Liu, Jun Zhang, S. H. Song, and Khaled B. Letaief proposed HierFAVG in 2019. Instead of making every client contact one distant cloud after local training, clients synchronize frequently with a nearby edge/fog server. Fog models synchronize less frequently with the cloud.

This creates two optimization clocks. It also corrects an important misconception: a hierarchy adds a logical stage, but is not necessarily slower. Cheap regional communication can reduce drift and expensive WAN traffic enough to reduce total time. Whether it succeeds depends on link costs, synchronization intervals, and how data distributions are grouped.

Learning objectives: explain both clocks; compute regional and cloud weighted averages; distinguish within-region from between-region heterogeneity; and design a controlled direct-versus-hierarchical experiment.

# Context

## 2) Prerequisites and key concepts

- `kappa_1`: client gradient steps between fog aggregations.
- `kappa_2`: fog aggregations between cloud aggregations.
- Cloud aggregation occurs every `kappa_1*kappa_2` client steps.
- Client-edge divergence means clients inside one fog disagree.
- Edge-cloud divergence means regional objectives disagree.

Example: `kappa_1=5`, `kappa_2=4` means five local steps, one fog average, repeated four times, followed by cloud aggregation after 20 local steps.

## 3) Historical and technical context

[[P002 - FedAvg]] showed how more local work reduces communication rounds. Cloud FL accesses many clients but uses costly WAN links. Edge-only FL uses fast local links but sees fewer clients. HierFAVG combines regional proximity with eventual global coverage.

# Problem

## 4) Problem addressed

The system minimizes the sample-weighted global loss without centralizing data:

$$F(w)=\sum_{\ell}\sum_{i\in C^\ell}\frac{|D_i^\ell|}{|D|}F_i^\ell(w).$$

It must balance local computation, regional communication, cloud communication, convergence, wall-clock time, and device energy.

## 5) Challenges identified

Making either interval larger saves messages but lets models optimize different objectives for longer. Two tiers also create two forms of non-IIDness: clients can disagree inside a region, and whole regions can disagree with one another.

# Research gap

## 6) Related literature and remaining gap

Cloud FedAvg and edge-only FedAvg each used one aggregation level. The missing piece was a three-tier averaging algorithm with convergence analysis and guidance for choosing the regional and cloud frequencies together.

# Proposed solution

## 7) Proposed solution

Each client performs local gradient descent. Every `kappa_1` steps, its fog computes a sample-weighted regional average and redistributes it. Every `kappa_2` regional averages, the cloud computes a sample-weighted average of fog models and redistributes it globally.

HierFAVG is not FedProx: it has no proximal term. It also does not add differential privacy, secure aggregation, asynchronous updates, or attacker defenses.

# Architecture

## 8) Architecture and system design

![[99 Assets/Diagrams/P010/P010-fig01-reconstructed-hierfavg.svg]]

Caption: reconstructed teaching diagram based on Figure 1, Figure 3, and Algorithm 1 of the [primary paper](https://arxiv.org/pdf/1905.06641). It is not an original paper figure.

Fog aggregation is not passive forwarding. It resets clients to a regional model several times before the cloud produces a new global model.

# Core equations

## 9) Algorithms, equations, and mechanisms

Regional aggregation:

$$w^\ell=\sum_{i\in C^\ell}\frac{|D_i^\ell|}{|D^\ell|}w_i^\ell.$$

Cloud aggregation:

$$w=\sum_{\ell}\frac{|D^\ell|}{|D|}w^\ell.$$

Worked example: Fog A combines models 2 and 4 from clients with 10 and 30 samples, giving `3.5`. Fog B represents 60 samples with model 8. The cloud gives `0.4*3.5 + 0.6*8 = 6.2`. This equals the instantaneous direct weighted average. After multiple regional training rounds, however, the optimization trajectory differs because clients repeatedly restart from regional rather than global models.

Smaller `kappa_1` controls within-region drift but increases cheap local traffic. Larger `kappa_2` saves WAN traffic but allows regional models to separate. Large `kappa_2` is safer when regional datasets are mutually similar.

# Experimental setup

## 10) Implementation and experimental setup

The simulation uses 50 clients, five edge servers, and one cloud. MNIST uses a 21,840-parameter CNN; CIFAR-10 uses a 5,852,170-parameter CNN. Mini-batch SGD uses batch size 20. MNIST starts at learning rate 0.01 with 0.995 decay; CIFAR-10 starts at 0.1 with 0.992 decay. The system model assumes homogeneous clients, 1 MHz client-edge bandwidth, 0.5 W transmit power, and cloud latency ten times client-edge latency.

## 11) Datasets, baselines, and metrics

The main baseline is cloud FL, represented by `kappa_2=1`. Data partitions include IID, client-level non-IID with regionally mixed data, and edge-level non-IID. Metrics include test accuracy, runtime to target accuracy `T_alpha`, and client energy to target accuracy `E_alpha`.

# Results

## 12) Results and what they actually demonstrate

With `kappa_1*kappa_2=60`, decreasing `kappa_1` reduced the epochs needed: cheap regional averaging restrained drift. When regional datasets were edge-IID, larger `kappa_2` caused little convergence loss. With edge-NIID data, infrequent cloud averaging slowed learning.

On MNIST edge-IID at target accuracy 0.85, runtime decreased from 385.9 s at `(60,1)` to 97.7 s at `(6,10)`. Energy was 29.4, 21.9, 10.1, then 19 J across the reported settings. Thus the fastest setting was not the lowest-energy setting.

The evidence supports benefits under the paper's simulated cost and data models. It does not prove that hierarchy always wins, that one interval transfers to production, or that model updates are private.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

The simulation assumes homogeneous devices and links, synchronous completion, fixed disjoint client groups, CNNs on MNIST/CIFAR-10, and no failures or stale updates. It omits secure aggregation, differential privacy, poisoning defense, personalization, and version-aware recovery. Large cloud intervals can create regional specialization when fog populations differ.

# Conclusions

## 14) Conclusions and practical implications

Hierarchy introduces a second optimization clock. Frequent fog averaging can cheaply reduce local divergence; cloud averaging restores global agreement. Both intervals must be chosen using measured costs and the statistical topology, not only the physical topology.

# Connections

## 15) Connections and research-area evolution

[[P002 - FedAvg]] supplies the averaging mechanism. [[P003 - FedProx]] supplies a different drift-control lever: a proximal penalty and unequal work. Combining them is plausible but not analyzed here. [[P006 - Lamport Clocks]] highlights missing production concerns such as versions, causality, and stale regional updates. Later work adds resource allocation, personalization, semi-asynchrony, and privacy.

# Compact glossary

## 16) Compact glossary

- **HierFAVG:** hierarchical federated averaging.
- **Regional average:** fog-level sample-weighted model.
- **Edge-IID:** aggregate regional distributions are similar.
- **Edge-NIID:** regional objectives remain different.
- **Non-monotonic energy:** extra communication first reduces costly computation, then becomes excessive itself.

# Open questions

- Can both intervals adapt from measured divergence safely?
- Should client-to-fog assignment follow geography, data similarity, or both?
- How should stale regional models be reconciled after WAN failure?

# Applied relevance

For 200 industrial sites behind ten fog nodes, local prediction can continue during WAN failure. Regional training may also continue, but the cloud must later consider model version, update age, and regional steps rather than blindly average stale and fresh fog models.

# Assessment

## 17) Five learning questions

1. What do `kappa_1` and `kappa_2` control?
2. Why can smaller `kappa_1` improve convergence while `kappa_1*kappa_2` remains fixed?
3. Why can an instantaneous hierarchical average equal direct averaging while repeated training differs?
4. Why is large `kappa_2` safer for edge-IID than edge-NIID data?
5. Why need the fastest setting not minimize energy?

## 18) Applied design exercise

Design HierFAVG for 200 sites and ten fogs. Specify grouping, initial intervals, deadlines, WAN-failure versioning, weighting, privacy, four metrics, and an experiment that fixes the cloud interval while changing regional frequency.

## 19) Self-assessment rubric and answer-before-feedback prompt

Score 0-4 on mechanism, weighted aggregation, non-IID reasoning, evidence interpretation, and experimental design. Maximum 20. Answer first and identify paper-supported conclusions versus deployment assumptions; explanations remain hidden until you respond.

# Review schedule

- [ ] #task Review HierFAVG mechanism ⏳ 2026-07-21
- [ ] #task Compare P002/P003/P010 ⏳ 2026-07-27
- [ ] #task Redesign for staleness/privacy ⏳ 2026-08-19
