---
id: P002
type: paper
kg_schema: 1
title: Communication-Efficient Learning of Deep Networks from Decentralized Data
short_title: FedAvg
authors:
  - H. Brendan McMahan
  - Eider Moore
  - Daniel Ramage
  - Seth Hampson
  - Blaise Aguera y Arcas
year: 2017
venue: AISTATS
status: lesson-created
date_studied: 2026-07-16
difficulty: foundational-intermediate
score:
assessment_status: formative-evaluated
last_evaluated: 2026-07-19
mastery_state: applied-with-gaps
evaluation_notes:
  - "[[EV-F-P002-2026-07-19 - FedAvg Historical Assessment]]"
paper_type: foundational
topics:
  - federated-learning
  - distributed-optimization
  - non-iid-learning
  - privacy-aware-ml
  - edge-computing
zotero_key:
doi:
previous_paper: "[[P001 - Attention Is All You Need]]"
next_paper: "[[P003 - FedProx]]"
introduces:
  - "[[FedAvg]]"
uses:
  - "[[Federated Learning]]"
  - "[[Non-IID Data]]"
motivates:
  - "[[Client Drift]]"
related_to:
  - "[[Cloud-Fog-Edge Architecture]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P002/P002-fig01-original-fedavg-algorithm.png"
  - "99 Assets/Diagrams/P002/P002-fig02-original-communication-curves.png"
review_1: 2026-07-17
review_2: 2026-07-23
review_3: 2026-08-15
---

# Central idea

## 1) Paper identification and why it matters

- Primary source: [McMahan, Moore, Ramage, Hampson, and Aguera y Arcas, AISTATS 2017](https://proceedings.mlr.press/v54/mcmahan17a.html).
- Why it matters: this is the foundational optimization paper for cross-device federated learning. It turns the vague idea of "train where the data lives" into a concrete algorithm and empirical benchmark suite [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a.html).
- Why it is the right next lesson: after [[P001 - Attention Is All You Need]], this shifts the learning track from model architecture to training under deployment constraints. That matters for cloud-fog-edge and intelligent infrastructure systems where data locality, bandwidth, and privacy are first-class constraints.

FedAvg trains one shared model across many devices by sending the current model to a sampled set of clients, letting each client do several local SGD steps, and then averaging the resulting client models with weights proportional to client data size. The authors report 10-100x fewer communication rounds than synchronized SGD on their tested tasks while remaining robust to non-IID and unbalanced client data [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a.html).

### Learning objectives

By the end of this lesson, you should be able to:

- distinguish centralized SGD, FedSGD, and FedAvg;
- derive and interpret data-size-weighted model aggregation;
- explain how client fraction `C`, local epochs `E`, and minibatch size `B` alter communication and computation;
- distinguish **non-IID** data from **unbalanced** data;
- diagnose when local training helps and when it creates client drift; and
- explain why keeping raw data local is not, by itself, a formal privacy guarantee.

# Context

## 2) Prerequisites and key concepts

- SGD: update parameters from minibatch gradients.
- Epoch: one pass over a local client dataset.
- Client fraction `C`: proportion of total clients sampled in a round.
- Non-IID: each client's data distribution can differ sharply from the global distribution.
- Weighted averaging: clients with more examples contribute more to the server update.

## 3) Historical and technical context

Before FedAvg, distributed deep learning mostly assumed data-center conditions: cheap communication, relatively stable workers, and data that could be randomized across machines. FedAvg explicitly targets phones and edge devices, where upload bandwidth can be around 1 MB/s or less and participation is intermittent [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf). The paper's key move is to exploit the fact that local compute on modern devices can be cheaper than communication, so extra client-side optimization can be used to save network rounds.

# Problem

## 4) Problem addressed

- Centralized training assumes raw data can be uploaded to a server.
- Mobile and edge data is often privacy-sensitive, bandwidth-heavy, and generated continuously on-device [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a.html).
- Client datasets are naturally unbalanced and non-IID, so classic distributed optimization assumptions break down [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

# Challenges identified

## 5) Challenges identified

- Communication, not compute, is the main bottleneck in the target setting [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- Only a fraction of devices can participate in any given round.
- Different clients may see very different local label distributions.
- Naive parameter averaging can fail for independently trained non-convex models, so the averaging scheme needs structure [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

# Research gap

## 6) Related literature and what gap remained

Related work already existed on distributed optimization, parameter averaging, and privacy-preserving learning, but not in the exact regime FedAvg cares about: many clients, partial participation, non-IID and unbalanced data, and communication as the dominant systems constraint [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf). The missing piece was a practical deep-learning algorithm that still worked when each client's objective `F_k(w)` could be a poor approximation of the global objective.

# Proposed solution

## 7) Proposed solution

The paper proposes Federated Averaging:

1. Sample a subset of clients.
2. Broadcast the current global model to them.
3. Let each selected client run local SGD for `E` epochs with minibatch size `B`.
4. Average the resulting client models on the server using data-size weights.

Author claim: this preserves the main optimization signal while dramatically reducing communication rounds [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a.html). My interpretation: FedAvg is best understood as the baseline tradeoff mechanism between local adaptation and global coordination.

# Architecture

## 8) Architecture and system design

System design:

- A central server maintains the global model `w_t`.
- There are `K` clients, client `k` owning local dataset `P_k` of size `n_k`.
- In each round, the server samples `m = max(C * K, 1)` clients and broadcasts `w_t`.
- Each selected client runs local training in parallel and returns an updated model.
- The server aggregates them into `w_(t+1)` using weighted averaging [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

This is synchronous round-based training. Importantly, the server does not receive raw data, but the paper does not itself provide cryptographic protection for updates; stronger privacy mechanisms are deferred to future work [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

Connected notes:

- [[Federated Learning]]
- [[Non-IID Data]]
- [[Client Drift]]
- [[Secure Aggregation]]
- [[Hierarchical Federated Learning]]

# Figures and Diagrams

## Primary figure

![[99 Assets/Diagrams/P002/P002-fig01-original-fedavg-algorithm.png]]

Caption: Algorithm 1 from the paper. The left column defines server sampling and weighted aggregation; the right column defines the client-side local SGD loop.

Provenance: `cropped original` from [the archival PMLR PDF](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf). No content was redrawn.

Why this figure matters:

It is the algorithm in the authors' own notation. Reading the two columns together makes the boundary precise: the server chooses clients and aggregates; each client receives the shared initialization and performs local optimization.

## Additional figures

![[99 Assets/Diagrams/P002/P002-fig02-original-communication-curves.png]]

Caption: Figure 2 from the paper: test accuracy versus communication rounds for MNIST CNN under IID and pathological non-IID partitions, and Shakespeare under IID and natural by-role partitions.

Provenance: `cropped original` from [the archival PMLR PDF](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf). No content was redrawn.

Why this figure matters: it shows both sides of the local-computation tradeoff. Several local epochs can reduce communication rounds dramatically, but the best setting depends on the data partition; aggressive local work is not universally optimal.

# Core equations

## 9) Algorithms, equations, and mechanisms

- Global objective:
  `f(w) = sum_(k=1..K) (n_k / n) F_k(w)`, where `F_k(w)` is the average loss on client `k` and `n = sum_k n_k` [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- Server aggregation:
  `w_(t+1) = sum_(k in S_t) (n_k / n_S) * w_(t+1)^k`, where `n_S = sum_(k in S_t) n_k`.
- Local update:
  for each minibatch `b`, client `k` applies `w <- w - eta * grad l(w; b)` for `E` local epochs [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

## Worked aggregation example

Suppose three selected clients hold `100`, `300`, and `600` examples and return the scalar parameter values `1.2`, `0.8`, and `1.0`. Their normalized data weights are `0.1`, `0.3`, and `0.6`, so

$$
w_{t+1}=0.1(1.2)+0.3(0.8)+0.6(1.0)=0.96.
$$

The client holding 600 examples has six times the influence of the client holding 100. This estimates the empirical objective over all participating examples, but it is not automatically the fairest policy if clients represent sites, people, or safety-critical subpopulations whose importance should not be proportional to record count.

## The three main control variables

| Variable | Meaning | Increasing it usually does | Main risk |
| --- | --- | --- | --- |
| `C` | fraction of clients sampled per round | incorporates more client distributions and costs more communication per round | scarce clients or bandwidth may limit participation |
| `E` | local epochs per selected client | reduces the number of synchronization rounds when objectives are aligned | stronger drift under heterogeneous data |
| `B` | local minibatch size | uses fewer, less noisy local updates per epoch as it grows | large batches can reduce useful stochasticity and change compute/memory needs |

Intuition:

- Larger `E` means more local progress before synchronization.
- Smaller `B` means more stochastic gradient steps per local epoch.
- Larger `C` means more clients smooth each round.

Technical takeaway:

FedAvg is not just "average once at the end." It is iterative model averaging from a shared round initialization. That shared initialization is why averaging remains useful even though naive averaging of independently trained neural networks can behave badly [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

# Experimental setup

## 10) Implementation and experimental setup

The authors report more than 2000 individual training runs while studying how `C`, `E`, `B`, and learning rate affect communication efficiency [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

- MNIST 2-layer MLP and CNN:
  100 clients, both IID and a pathological non-IID partition where each client mostly sees only two digits [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- Shakespeare next-character prediction:
  a 2-layer LSTM with 256 hidden units per layer, partitioned naturally by play role, which is both unbalanced and non-IID [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- CIFAR-10:
  100 balanced IID clients, CNN from the TensorFlow tutorial, used to compare against standard SGD and FedSGD [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- Large-scale next-word prediction:
  10 million public posts from a large social network, grouped by author into over 500,000 clients, evaluated with top-1 next-word accuracy over a 10,000-word vocabulary [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

Baselines:

- FedSGD: one gradient-style update per communication round.
- Standard centralized SGD for the CIFAR-10 comparison [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

Metrics:

- test accuracy
- communication rounds to a target accuracy
- relative speedup in communication rounds

# Results

## 12) Results and what they actually demonstrate

- On MNIST IID data, increasing local computation reduced rounds to target accuracy by 35x for the CNN and 46x for the 2NN relative to the baseline configuration reported by the authors [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- On pathological non-IID MNIST, the speedups were smaller but still substantial, around 2.8x to 3.7x in the cited comparison [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- On CIFAR-10, FedAvg reached 85% test accuracy in 2,000 communication rounds, while standard SGD needed 99,000 rounds to reach the same target in the paper's accounting, and Table 3 reports 49.5x to 64.3x fewer rounds for FedAvg than standard SGD depending on the target accuracy [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- On the large-scale next-word task, FedAvg reached 10.5% top-1 accuracy in 35 rounds versus 820 for FedSGD in the cited setting, a 23x reduction [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

# What the results demonstrate

- Local computation can be traded for fewer synchronization rounds.
- FedAvg remains useful even when data is strongly non-IID.
- Partial participation with a modest client fraction can already work well.
- Model averaging from a shared initialization can sometimes improve generalization rather than only speeding communication [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).

# What the results do not demonstrate

- The paper does not prove convergence guarantees for the general non-convex, heterogeneous setting.
- It does not show robustness to adversarial or Byzantine clients.
- It does not establish formal privacy guarantees by itself.
- It does not fully solve systems heterogeneity; the later FedProx line is more explicit about that [Li et al., 2020](https://proceedings.mlsys.org/paper_files/paper/2020/hash/1f5fe83998a09396ebe6477d9475ba0c-Abstract.html).

# Assumptions

- Training proceeds synchronously in communication rounds.
- A central coordinator exists and can sample clients.
- Clients can do meaningful local computation when selected.
- Aggregated updates are honest enough to optimize the model.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

- Very large local training can plateau or diverge; the Shakespeare experiments show too-large `E` can hurt [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf).
- The main evidence is empirical rather than theoretical.
- Some experiments use proxy datasets and a controlled environment instead of full production device behavior.
- Privacy benefits are practical and architectural, not formal. The paper explicitly points to differential privacy and secure aggregation as future directions, and later notes secure aggregation as a follow-up development [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a/mcmahan17a.pdf); [Bonawitz et al., 2017](https://research.google/pubs/practical-secure-aggregation-for-privacy-preserving-machine-learning/).

# My understanding

FedAvg is the optimization primitive that makes federated learning operational. The core idea is simple, but the important engineering insight is not "average models" in isolation. It is "average models after coordinated, limited local training from the same global starting point." That distinction is why the method can survive non-convexity and heterogeneity better than naive averaging suggests.

# Misconceptions corrected

- Federated learning is not the same as privacy by proof. FedAvg keeps raw data local, but that alone is not equivalent to differential privacy or secure multi-party computation.
- Non-IID data does not automatically make federated optimization impossible. It makes it harder and changes the tradeoffs.
- More local epochs are not always better. Communication savings can flip into client drift and unstable optimization.

# Conclusions and practical implications

## 14) Conclusions and practical implications

**Authors' conclusion:** increasing client-side computation can reduce communication rounds substantially, and iterative averaging from a shared initialization can work on the paper's non-IID and unbalanced benchmarks [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a.html).

**Practical implication:** FedAvg is the correct first baseline when data must remain across sites or devices, but deployment requires more than choosing `E`. Monitor client participation, per-client or subgroup quality, update norms, round latency, and privacy mechanisms separately. Data-size weighting optimizes the example-weighted objective; it does not automatically guarantee client-level fairness.

# Connections

## 15) Connections to previous papers and how the area is evolving

- Extends: classical distributed SGD by moving more optimization work onto the clients.
- Leads to: [[P003 - FedProx]], which explicitly targets statistical and systems heterogeneity [Li et al., 2020](https://proceedings.mlsys.org/paper_files/paper/2020/hash/1f5fe83998a09396ebe6477d9475ba0c-Abstract.html).
- Related concept: [[Federated Learning]]
- Related concept: [[Non-IID Data]]
- Related concept: [[Client Drift]]
- Related concept: [[Secure Aggregation]]
- Deployment context: [[Hierarchical Federated Learning]]

## Research area evolution

This paper establishes the baseline loop. Later work adds the missing pieces:

- security and privacy layers such as secure aggregation [Bonawitz et al., 2017](https://research.google/pubs/practical-secure-aggregation-for-privacy-preserving-machine-learning/)
- heterogeneity-aware optimization such as FedProx [Li et al., 2020](https://proceedings.mlsys.org/paper_files/paper/2020/hash/1f5fe83998a09396ebe6477d9475ba0c-Abstract.html)
- production-scale systems design for on-device deployment

# Compact glossary

## 16) Compact glossary

- Federated learning: training a shared model while data remains on distributed clients.
- Client drift: local models move toward their own client objectives and away from a good global update.
- Non-IID: client data distributions differ across users or sites.
- Partial participation: only a subset of clients join a round.
- FedSGD: federated baseline with one gradient-style update per round.
- Secure aggregation: cryptographic protocol that hides individual client updates while revealing their aggregate.

# Open questions

- When should `E` be decayed across rounds to control client drift?
- How much of FedAvg's empirical success depends on careful client sampling and learning-rate tuning?
- Which privacy mechanism should be added first in a real intelligent-infrastructure deployment: secure aggregation, differential privacy, or both?

# Applied relevance

For Mihai's interests, FedAvg is the baseline algorithm for any learning system that spans cloud, fog, and edge layers. If devices or sites cannot share raw data because of governance, latency, or bandwidth limits, FedAvg is the first method to evaluate. The practical implication is clear: architecture decisions about data locality and communication cadence are part of the learning algorithm, not just the infrastructure.

# Assessment

> [!success] Historical formative evaluation recorded
> Mihai's original answers and prior-chat feedback were backfilled on 2026-07-19 in [[EV-F-P002-2026-07-19 - FedAvg Historical Assessment]]. The preserved historical result is **16/20**, with strong FedAvg, privacy, hierarchy, and resilience reasoning and targeted gaps in non-IID terminology, weighted arithmetic, conditional latency analysis, and experimental completeness.

## 17) Five learning questions of increasing difficulty

1. What exact systems bottleneck does FedAvg try to reduce, and why is that bottleneck dominant in the paper's target setting?
2. Why is FedAvg more than "just averaging separately trained neural networks"?
3. How do `C`, `E`, and `B` change the communication-computation tradeoff?
4. Why can increasing local epochs help early in training but hurt later or under strong heterogeneity?
5. If client datasets are very different and client availability is irregular, what specific weakness of FedAvg motivates FedProx?

## 18) Applied design or reasoning exercise

Design a cloud-fog-edge training pipeline for anomaly detection across 200 industrial sites where raw telemetry cannot leave each site. Decide:

- what counts as a client
- how often the cloud should coordinate rounds
- whether you would start with FedAvg or immediately move to a heterogeneity-aware variant
- which privacy layer you would add first and why

State one main failure mode you expect and one monitoring signal you would track.

## 19) Self-assessment rubric and answer-before-feedback prompt

- 1: I can repeat the headline idea but not explain the mechanism.
- 2: I can describe the round structure and the role of local epochs.
- 3: I can explain why non-IID data matters and where FedAvg can fail.
- 4: I can compare FedAvg to FedSGD and justify parameter tradeoffs.
- 5: I can decide when FedAvg is sufficient and when a follow-up method is needed.

### Answer before revealing explanations

Answer the five questions and the applied exercise in your own words first. Be explicit about where the privacy guarantee comes from, because "data stays local" is not a sufficient answer on its own.

# Flashcards

- Federated learning shifts training toward `send model to data` rather than `send data to model`. #card
- FedAvg round: server broadcast -> local SGD on sampled clients -> weighted model averaging. #card
- Non-IID client data means a client's local objective can be a poor approximation of the global objective. #card
- FedAvg reduces communication by increasing local computation between synchronization rounds. #card

# Review schedule

- First review: `2026-07-17`
- Second review: `2026-07-23`
- Third review: `2026-08-15`
- [ ] #task Complete Day 1 review for [[P002 - FedAvg]] ⏳ 2026-07-17
- [ ] #task Complete Day 7 review for [[P002 - FedAvg]] ⏳ 2026-07-23
- [ ] #task Complete Day 30 review for [[P002 - FedAvg]] ⏳ 2026-08-15
