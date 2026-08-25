---
id: P003
type: paper
kg_schema: 1
title: Federated Optimization in Heterogeneous Networks
short_title: FedProx
authors:
  - Tian Li
  - Anit Kumar Sahu
  - Manzil Zaheer
  - Maziar Sanjabi
  - Ameet Talwalkar
  - Virginia Smith
year: 2020
venue: MLSys
status: lesson-created
date_studied: 2026-07-17
difficulty: intermediate
score:
assessment_status: formative-evaluated
last_evaluated: 2026-07-19
mastery_state: reconstructed
evaluation_notes:
  - "[[EV-F-P003-2026-07-19 - FedProx Formative Assessment]]"
paper_type: foundational-follow-up
topics:
  - federated-learning
  - systems-heterogeneity
  - statistical-heterogeneity
  - distributed-optimization
  - edge-computing
zotero_key:
doi:
arxiv_id: "1812.06127"
previous_paper: "[[P002 - FedAvg]]"
next_paper: "[[P004 - FlashAttention]]"
introduces:
  - "[[FedProx]]"
extends:
  - "[[P002 - FedAvg]]"
addresses:
  - "[[Client Drift]]"
uses:
  - "[[Federated Learning]]"
  - "[[Non-IID Data]]"
related_to:
  - "[[Cloud-Fog-Edge Architecture]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P003/P003-fig02-original-heterogeneity-results.png"
  - "99 Assets/Diagrams/P003/P003-fig01-primary.svg"
review_1: 2026-07-18
review_2: 2026-07-24
review_3: 2026-08-16
---

# Central idea

## 1) Paper identification and why it matters

**Paper:** Tian Li, Anit Kumar Sahu, Manzil Zaheer, Maziar Sanjabi, Ameet Talwalkar, and Virginia Smith, *Federated Optimization in Heterogeneous Networks*, Proceedings of MLSys 2020. Primary sources: [official MLSys page](https://proceedings.mlsys.org/paper/2020/hash/1f5fe83998a09396ebe6477d9475ba0c-Abstract.html), [archival PDF](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf), and [arXiv:1812.06127](https://arxiv.org/abs/1812.06127).

FedProx asks what happens when the clean FedAvg round meets the real edge: clients have different data, processors, batteries, and network conditions. Its answer is deliberately small but influential: accept different amounts of local work and add a quadratic **proximal term** that discourages each client model from moving too far from the current global model. When the proximal coefficient `mu = 0` and all clients complete the prescribed work, the method reduces to FedAvg [Li et al., 2020, Sec. 3](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

Why it matters for this learning path: [[P002 - FedAvg]] established the basic communication-efficient loop. FedProx is the first focused test of whether you can reason about **optimization and systems behavior together**. In a cloud-fog-edge system, a slow site is not merely a scheduling nuisance; dropping it may also remove a distinctive data distribution and bias the learned model.

# Context

## 2) Prerequisites and key concepts

- **Federated objective:** a weighted sum of client objectives, usually weighted by local sample counts.
- **Non-IID / statistical heterogeneity:** clients' data distributions and therefore their loss landscapes differ.
- **Systems heterogeneity:** clients differ in compute, memory, connectivity, availability, or energy, so they cannot all complete identical work.
- **Straggler:** a selected client that cannot finish the prescribed local computation before a round deadline.
- **Client drift:** local optimization follows a client's own objective and may move away from a direction that helps the global objective.
- **Proximal term:** a penalty for moving far from a reference point. Here the reference is the current global model.
- **Inexact local solution:** a client need not minimize its local subproblem exactly; the residual local gradient measures how incomplete its work is.

Revisit from the previous lesson: FedAvg's communication benefit comes from doing multiple local SGD steps. The same extra local work creates the drift that FedProx tries to control.

## 3) Historical and technical context

[[P002 - FedAvg]] showed that local SGD plus model averaging could reduce communication rounds dramatically, but it was primarily an empirical algorithm and did not give general convergence guarantees for heterogeneous, non-convex federated networks [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a.html). By 2020, production-oriented federated systems also made the straggler problem concrete: constrained devices might be dropped if they missed a round deadline.

The FedProx paper unifies two effects that are often treated separately. A system policy such as dropping slow clients changes which local objectives participate; therefore systems heterogeneity can amplify statistical heterogeneity. The authors explicitly frame this interaction as central to the method [Li et al., 2020, Secs. 1-3](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

# Problem

## 4) Problem addressed

The target is the usual federated objective

$$
\min_w f(w)=\sum_{k=1}^{N}p_kF_k(w), \qquad p_k\ge 0, \quad \sum_k p_k=1,
$$

where `F_k` is client `k`'s local loss. FedAvg assumes selected clients perform a fixed amount of local work before aggregation. In a heterogeneous network, that creates an uncomfortable choice:

1. wait for slow clients and lengthen the round;
2. drop them and possibly bias participation; or
3. aggregate incomplete updates without controlling how inconsistent they are.

At the same time, increasing local epochs saves communication but can move client models toward incompatible local optima and destabilize training [Li et al., 2020, Sec. 3.1](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

# Challenges identified

## 5) Challenges identified

- **Coupled heterogeneity:** compute/network differences affect which data distributions contribute.
- **Variable local progress:** one fixed epoch count is unrealistic across devices and rounds.
- **Drift under non-IID data:** more local work can improve communication efficiency while harming global convergence.
- **Partial participation:** theory and practice must handle only a subset of clients per round.
- **Non-convex objectives:** neural-network losses rule out relying only on convex optimization arguments.
- **Tunable restraint:** too little proximal regularization behaves like unstable FedAvg; too much can prevent useful local progress.

# Research gap

## 6) Related literature and what gap remained

- **FedAvg** supplied the practical baseline but not a unified treatment of variable local work, non-IID data, partial participation, and general non-convex objectives [McMahan et al., 2017](https://proceedings.mlr.press/v54/mcmahan17a.html).
- **DANE/AIDE-style distributed optimization** already used proximal ideas and gradient corrections in data-center settings. FedProx's appendix reports that its federated adaptation, FedDANE, was unstable on their non-IID synthetic settings even when more clients were sampled [Li et al., 2020, Appendix B](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).
- **Federated multi-task learning** treated clients as related but distinct tasks; FedProx instead retained one shared global model.
- **Bounded-gradient-dissimilarity assumptions** existed in optimization theory, but had not been combined with this particular federated algorithmic setting.

The remaining gap was a lightweight modification of FedAvg that could incorporate unequal local work, stabilize statistically heterogeneous updates, and admit convergence analysis under explicit assumptions.

# Proposed solution

## 7) Proposed solution

FedProx changes two things:

1. **Variable work:** selected clients may return partial, differently accurate solutions instead of all being forced to complete the same number of epochs.
2. **Proximal restraint:** client `k` approximately minimizes its local loss plus a penalty for moving away from the round's global model `w_t`.

The authors' claim is that these changes improve robustness and permit convergence analysis in heterogeneous networks [Li et al., 2020](https://proceedings.mlsys.org/paper/2020/hash/1f5fe83998a09396ebe6477d9475ba0c-Abstract.html). My interpretation is narrower: FedProx is a **trust-region-like guardrail for local training**, not a universal cure for heterogeneity. It limits how far local optimization may exploit a locally misleading objective, but it neither identifies the right `mu` automatically nor corrects all forms of participation bias.

# Architecture

## 8) Architecture and system design

One synchronous round is:

1. The server samples `K` of `N` clients and broadcasts `w_t`.
2. Each selected client solves the FedProx subproblem using whatever local work its resources allow.
3. Clients return their partial models. The algorithmic framework describes a `gamma_k^t`-inexact solution for every client and round.
4. The server averages returned models to obtain `w_(t+1)` [Li et al., 2020, Algorithm 2](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

The architecture remains centralized and round-based. It does not add a fog tier, asynchronous aggregation, secure aggregation, Byzantine filtering, or differential privacy. Those would be separate system layers.

Connected notes: [[Federated Learning]], [[Non-IID Data]], [[Client Drift]], [[Cloud-Fog-Edge Architecture]], and [[Hierarchical Federated Learning]].

# Figures and Diagrams

## Primary figure

![[99 Assets/Diagrams/P003/P003-fig02-original-heterogeneity-results.png]]

Caption: Figure 1 from the paper reports training loss over communication rounds on five datasets while the simulated fraction of stragglers increases from `0%` to `50%` to `90%`. It compares FedAvg, FedProx with variable local work but `mu = 0`, and FedProx with `mu > 0`.

Provenance: `cropped original` from [the archival MLSys PDF](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf). No content was redrawn.

Why this figure matters: it separates two interventions in the authors' own evidence. Comparing FedAvg with FedProx at `mu = 0` isolates the effect of accepting variable completed work; comparing the two FedProx curves shows the added proximal term's stabilizing effect. The plot demonstrates behavior in the paper's simulated straggler settings, not that one `mu` works for every deployment.

## Supplementary architecture interpretation

![[99 Assets/Diagrams/P003/P003-fig01-primary.svg]]

Caption: One FedProx round, reconstructed to emphasize the two changes relative to FedAvg: clients may complete different amounts of work, and every local objective is tethered to the current global model by the `mu/2 ||w-w_t||^2` term.

Provenance: `reconstructed` from [Algorithm 2 and Equation 2 in the archival paper](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf); it is not an original paper figure.

Why this supporting figure matters: the original result plot shows the evidence, while this clearly labeled reconstruction separates **systems heterogeneity** (different work completed) from **statistical control** (the global-model anchor).

# Core equations

## 9) Algorithms, equations, and mechanisms

### Local FedProx subproblem

$$
h_k(w;w_t)=F_k(w)+\frac{\mu}{2}\lVert w-w_t\rVert_2^2.
$$

The gradient used by a local optimizer is

$$
\nabla h_k(w;w_t)=\nabla F_k(w)+\mu(w-w_t).
$$

Intuition: `grad F_k(w)` pulls toward a solution preferred by client `k`; `mu(w-w_t)` acts like a spring pulling back toward the shared starting point. At the first local step, `w=w_t`, so the spring force is zero. It grows only as the local model moves away.

- `mu = 0`: no tether; with uniform completed work this is FedAvg.
- small `mu`: weak drift control.
- large `mu`: strong stability, but local learning may become too conservative.

This is a **soft penalty**, not a hard constraint on distance.

### Inexactness as a model of variable work

A returned client model `w_k*` is `gamma_k^t`-inexact when

$$
\lVert\nabla h_k(w_k^*;w_t)\rVert
\le \gamma_k^t\lVert\nabla h_k(w_t;w_t)\rVert,
\qquad 0\le\gamma_k^t\le1.
$$

Smaller `gamma_k^t` means a more accurately solved local subproblem; `gamma=0` means an exact stationary solution. Different `gamma_k^t` values formalize clients doing different amounts of work [Li et al., 2020, Definition 2](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

### B-local dissimilarity

The analysis compares the typical magnitude of local gradients with the global gradient. Informally,

$$
B(w)^2 \approx
\frac{\mathbb{E}_k[\lVert\nabla F_k(w)\rVert^2]}
{\lVert\nabla f(w)\rVert^2}.
$$

Large `B` means local directions are large relative to the global direction, a warning that clients disagree strongly. The theorem gives **sufficient**, not necessary, parameter conditions under smoothness, lower-Hessian, bounded-dissimilarity, partial-participation, and inexactness assumptions. Its qualitative message is more useful than memorizing the long constant: as dissimilarity `B` or inexactness `gamma` rises, safe progress requires stronger control and/or more participating clients [Li et al., 2020, Sec. 4](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

# Experimental setup

## 10) Implementation and experimental setup

- The authors implemented FedAvg and FedProx in TensorFlow 1.10.1 and used SGD as the local solver.
- Experiments simulated one server and `N` devices on a machine with two Intel Xeon E5-2650 v4 CPUs and eight NVIDIA 1080 Ti GPUs.
- Ten clients were selected per round for every dataset; client data used an 80/20 local train/test split and batch size 10.
- Learning rates were tuned using FedAvg with one local epoch and no systems heterogeneity, then reused for the corresponding comparisons; the paper reports no learning-rate decay.
- For the main systems-heterogeneity simulation, `E=20`. A chosen 0%, 50%, or 90% of clients were treated as stragglers and assigned a uniformly random number of epochs from 1 to `E`. FedAvg dropped these incomplete clients; FedProx incorporated their partial updates.
- The paper reports communication rounds rather than FLOPs or measured wall-clock time, treating each round as an aggregation timestamp [Li et al., 2020, Sec. 5 and Appendix C.2](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

Important reproducibility detail: the experiments sampled clients uniformly and weighted returned updates by local sample count, whereas the paper's theorem analyzes sampling proportional to `p_k` followed by a simple average. The authors explicitly acknowledge this theory/implementation mismatch and report similar relative behavior under both schemes [Li et al., 2020, Sec. 5.1](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

| Dataset | Federated partition and model | Devices / samples |
| --- | --- | --- |
| Synthetic | 10-class multinomial logistic regression; `alpha,beta` control model/data heterogeneity; 30 clients with power-law sample counts | 30 / varies |
| MNIST | multinomial logistic regression; each client receives only two digits and power-law sample counts | 1,000 / 69,035 |
| FEMNIST | multinomial logistic regression on ten lowercase classes; each client receives five classes | 200 / 18,345 |
| Shakespeare | next-character prediction; speaking role = client; 2-layer LSTM, 100 hidden units, 8D embeddings | 143 / 517,106 |
| Sent140 | tweet sentiment; account = client; 2-layer LSTM, 256 hidden units, pretrained 300D GloVe embeddings | 772 / 40,783 |

The dataset counts and model details come from Table 1 and Appendix C.1 of the [archival paper](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

**Baselines/comparisons:** FedAvg is the primary baseline. The ablation separates `FedProx(mu=0)` with partial updates from `FedProx(mu>0)`, isolating the benefits of accepting partial work and of proximal control. A supplementary experiment compares FedDANE on synthetic data.

**Metrics:** global training loss, test accuracy, communication rounds, and an empirical gradient-dissimilarity measure. The evaluation is about convergence robustness under simulated heterogeneity; it is not a deployment benchmark for energy, bandwidth, tail latency, or fairness.

# Results

## 12) Results and what they actually demonstrate

**Authors' reported findings:**

- Under non-IID data, accepting partial updates with `mu=0` was generally more stable and faster than dropping stragglers. On perfectly IID synthetic data, accepting partial work produced little benefit, which supports the claimed interaction between systems and statistical heterogeneity [Li et al., 2020, Sec. 5.2 and Appendix C.3](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).
- As synthetic statistical heterogeneity increased, FedAvg (`mu=0` with uniform completed work) converged worse. Suitable `mu>0` values stabilized training and could turn divergent runs into convergent ones; on IID data, the penalty could slow convergence [Li et al., 2020, Sec. 5.3](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).
- In the highly heterogeneous simulation with 90% stragglers, the archival paper reports a **22 percentage-point average improvement in test accuracy** over FedAvg across the five displayed datasets. This is an absolute accuracy difference under the paper's simulation and stopping rules, not a universal 22% relative improvement [Li et al., 2020, Figure 7](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).
- The measured local-gradient dissimilarity tracked poor convergence, supporting the paper's choice of a heterogeneity proxy. This is empirical consistency, not proof that the metric will predict every production workload.

**My interpretation:** the strongest evidence is not that one fixed `mu` always wins. It is the ablation showing two separate levers: accepting partial work combats biased exclusion, while a positive proximal coefficient controls the extra optimization instability that partial, non-IID updates can introduce.

# What the results demonstrate

- A very small modification to a federated local objective can materially improve stability in the tested heterogeneous settings.
- Straggler handling and optimization cannot be designed independently when client speed correlates with client data.
- The proximal term is most valuable when local objectives disagree; it may be needless friction when data is close to IID.
- FedProx provides a tractable bridge from FedAvg's empirical recipe to convergence reasoning with partial participation and variable local accuracy.

# What the results do not demonstrate

- They do not show that FedProx is optimal or that one `mu` transfers across tasks.
- They do not establish production wall-clock, bandwidth, energy, or monetary savings.
- They do not evaluate adversarial clients, poisoning, unreliable update transport, privacy leakage, secure aggregation, or differential privacy.
- They do not prove demographic or client-level fairness; retaining slow clients can reduce one selection bias without solving fairness generally.
- They do not compare against later drift-correction methods such as SCAFFOLD, published in the same year [Karimireddy et al., 2020](https://proceedings.mlr.press/v119/karimireddy20a.html).

# Assumptions

- A central coordinator and synchronous aggregation rounds exist.
- Selected clients return honest, usable model parameters.
- Local objectives are smooth; the non-convex theorem also assumes a lower Hessian bound and a positive effective proximal curvature.
- Local gradient dissimilarity is bounded in the region being analyzed.
- The theoretical inexactness parameter meaningfully represents local work.
- The simulated straggler mechanism is an adequate proxy for the deployment being reasoned about.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

- **`mu` tuning:** the paper searches `{0.001, 0.01, 0.1, 1}` and reports a simple adaptive heuristic on synthetic data. Automatic robust tuning remains open [Li et al., 2020, Sec. 5.3.2](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).
- **Over-regularization:** a large `mu` can freeze useful local progress and slow nearly IID training.
- **Under-regularization:** a small `mu` may not prevent drift or divergence.
- **Selection bias remains possible:** incorporating partial work helps only when a client returns something. Devices that are never selected or never connect remain absent.
- **Round synchrony:** FedProx does not itself solve stale asynchronous updates or multi-tier aggregation delays.
- **Small-model evidence:** logistic regression and relatively small LSTMs do not establish behavior for modern foundation models.
- **Simulation-to-deployment gap:** systems heterogeneity is imposed through random epoch budgets, not measured phone/site traces; rounds are used instead of wall-clock time.
- **Theory/implementation gap:** the principal experiments use a sampling/weighting scheme different from the analyzed one.
- **Privacy edge case:** keeping raw data local does not make client updates private. FedProx needs separate privacy mechanisms.

# My understanding

FedProx is best remembered as **FedAvg plus two heterogeneity accommodations**: accept unequal local progress, and tether every local model to the shared round initialization. The first change prevents throwing away all information from slower clients; the second limits the statistical damage of aggregating updates produced by different amounts of work on different objectives.

# Misconceptions corrected

- A straggler is not only a slow machine; dropping it can change the training distribution.
- `mu` is not a learning rate. It changes the local objective's geometry and the strength of the anchor to `w_t`.
- `mu=0` equals FedAvg only when the remaining round and work assumptions align; FedProx with partial updates and `mu=0` differs from a FedAvg implementation that drops incomplete clients.
- The proximal term does not guarantee privacy, fairness, robustness to attackers, or a good global model.
- A convergence theorem supplies sufficient progress under assumptions; it does not promise that every practical `mu`, client sample, or neural network will converge.

# Conclusions and practical implications

## 14) Conclusions and practical implications

**Authors' conclusion:** variable local work plus the proximal objective improves robust convergence across the tested heterogeneous federated datasets and permits convergence guarantees under a bounded-dissimilarity framework [Li et al., 2020, Sec. 6](https://proceedings.mlsys.org/paper/2020/file/1f5fe83998a09396ebe6477d9475ba0c-Paper.pdf).

**Practical implication:** use FedProx as a serious baseline when client compute capacity and data distributions both vary. Treat `mu`, local work budgets, client selection, and the straggler deadline as coupled design parameters. Monitor not only global validation loss but also per-client update norms, participation rates, work completed, and performance by client/site group.

# Connections

## 15) Connections to previous papers and how the area is evolving

- **From [[P002 - FedAvg]]:** FedAvg trades local computation for fewer communication rounds. FedProx shows why that trade can fail under heterogeneity and adds an explicit restraint.
- **To [[P001 - Attention Is All You Need]]:** the connection is systems-level. Federating transformer-sized models magnifies local compute, memory, and communication variation; a heterogeneity-aware optimizer becomes more important, but FedProx alone does not solve the Transformer's communication payload or quadratic attention cost.
- **To cloud-fog-edge research:** a fog aggregator may reduce WAN traffic, yet it adds another source of unequal progress and biased participation. The FedProx idea can stabilize local/site updates, but a hierarchical algorithm needs a fresh convergence and staleness analysis.
- **Evolution after FedProx:** SCAFFOLD uses control variates to correct client drift directly rather than only limiting distance from `w_t` [Karimireddy et al., 2020](https://proceedings.mlr.press/v119/karimireddy20a.html). Adaptive federated optimizers move adaptivity to the server update. Later work increasingly separates heterogeneity, personalization, fairness, privacy, asynchronous execution, and system efficiency instead of expecting one optimizer to solve all of them.

Progression decision: no prior answers are recorded for P001 or P002, so today's questions deliberately revisit architectural privacy, local work, and client drift. After Mihai answers, the next selection should alternate away from a third consecutive narrow FedAvg variant and sample a broader high-impact or recent ML-systems paper.

# Compact glossary

## 16) Compact glossary

- **FedProx:** FedAvg-like federated optimization with variable local solution accuracy and a proximal local objective.
- **Proximal coefficient (`mu`):** strength of the quadratic penalty anchoring a client model to `w_t`.
- **Statistical heterogeneity:** client objectives differ because their data distributions differ.
- **Systems heterogeneity:** client resource and availability differences produce unequal computation or communication.
- **Straggler:** selected client unable to finish prescribed work before a deadline.
- **`gamma`-inexactness:** residual-gradient criterion describing how accurately a local subproblem was solved.
- **B-local dissimilarity:** theoretical measure comparing local-gradient magnitudes with the global gradient.
- **Partial participation:** only a subset of clients participates in each round.
- **Absolute accuracy improvement:** subtraction in percentage points, not a relative percentage change.

# Open questions

- Can `mu` be adapted using update disagreement without leaking sensitive client information?
- In a hierarchical topology, should the proximal anchor be the fog model, the cloud model, or both?
- How does client availability correlated with geography, hardware age, or organizational role alter fairness?

# Applied relevance

FedProx is directly relevant to cross-site intelligent infrastructure: industrial plants, buildings, substations, and transport nodes often have both different telemetry and different compute/network budgets. Its lesson is architectural: a deadline policy changes the statistical population that trains the model.

# Assessment

> [!success] Formative evaluation recorded
> Mihai's 2026-07-19 answers, feedback, gap diagnosis, and reassessment plan are stored in [[EV-F-P003-2026-07-19 - FedProx Formative Assessment]]. Current evidence supports reconstructed mechanism knowledge and applied cloud-fog-edge reasoning, with targeted revision needed for client drift, controlled ablations, and update privacy.

## 17) Five learning questions of increasing difficulty

1. **Recall:** What two distinct kinds of heterogeneity does FedProx address?
2. **Mechanism:** In the local gradient `grad F_k(w) + mu(w-w_t)`, what does each term do, and why is the proximal force zero at the start of local training?
3. **Comparison:** Why is `FedProx(mu=0)` with partial client work not always operationally identical to FedAvg?
4. **Diagnosis:** Suppose training is stable on IID data but diverges as each client is restricted to two labels and local epochs increase. Explain the likely mechanism and predict how very small, moderate, and very large `mu` values might behave.
5. **Critical reasoning:** A fleet's slowest devices belong mainly to rural sites with unusual sensor distributions. Compare dropping them, accepting their partial FedAvg-style updates, and accepting partial FedProx updates. Discuss convergence, bias, latency, and what remains unsolved.

## 18) Applied design and reasoning exercise

Design a hierarchical cloud-fog-edge anomaly detector for 200 industrial sites grouped behind 10 regional fog nodes. Raw time-series data cannot leave a site. Edge devices have unequal GPUs and intermittent uplinks; rare faults occur mostly at older, slower sites.

Specify:

- what constitutes a client at each aggregation tier;
- the edge-to-fog and fog-to-cloud round/deadline policy;
- whether the proximal anchor should be the latest fog model, cloud model, or a two-level combination;
- how you would choose or adapt `mu` without using the test set;
- four monitoring signals, including at least one optimization signal and one participation/fairness signal;
- one experiment that separates the benefit of partial-update inclusion from the benefit of the proximal term.

## 19) Self-assessment rubric and answer-before-reveal prompt

Score yourself from 0 to 4 on each dimension (20 points total):

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | cannot distinguish heterogeneity types | names one | defines both | links them | predicts their interaction |
| Mechanism | cannot state update | repeats equation | explains spring intuition | explains `mu` extremes | reasons about `mu`, `E`, and `gamma` jointly |
| Evidence | no result recall | vague "better" | identifies main baseline | interprets 22 points correctly | separates evidence from unsupported claims |
| Critical analysis | accepts claims | names one limitation | names several | maps limitations to deployment | proposes tests/mitigations |
| System design | incomplete | generic FL loop | workable topology | justified policies/metrics | ablation isolates causal mechanisms |

> **Before revealing the explanations:** answer Questions 1-5 and the design exercise in your own words. Mark every assumption, and explicitly state whether each privacy or fairness property comes from FedProx or from a separate mechanism.

# Flashcards

- FedProx local objective: `F_k(w) + (mu/2)||w-w_t||^2`; the extra term anchors local training to the round's global model. #card
- Systems heterogeneity can create statistical bias when slow clients with distinctive data are dropped. #card
- `mu=0` removes the proximal penalty; operational equivalence to FedAvg also depends on work-completion and aggregation policies. #card
- A 22 percentage-point improvement is an absolute difference, not automatically a 22% relative gain. #card

# Review schedule

- First review: `2026-07-18`
- Second review: `2026-07-24`
- Third review: `2026-08-16`
- [ ] #task Complete Day 1 review for [[P003 - FedProx]] ⏳ 2026-07-18
- [ ] #task Complete Day 7 review for [[P003 - FedProx]] ⏳ 2026-07-24
- [ ] #task Complete Day 30 review for [[P003 - FedProx]] ⏳ 2026-08-16
