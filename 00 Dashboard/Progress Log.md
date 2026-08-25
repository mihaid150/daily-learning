# Progress Log

## 2026-08-18

- Recorded P005 incremental Question 4 in [[EV-I-P005-2026-08-18-Q4 - Mamba State Boundaries]]: good selective-retention intuition, but missing distinct document, user, session, and sensor-episode boundary policies and lifecycle controls.
- Recorded P005 incremental Question 3 in [[EV-I-P005-2026-08-18-Q3 - Mamba Fog Hardware Crossover]]: useful workload/hardware intuition, but no measured crossover and an unsupported device ordering; scheduled a matched-quality latency, power, energy, memory, and thermal benchmark criterion.
- Recorded P005 incremental Question 2 in [[EV-I-P005-2026-08-18-Q2 - Mamba Explicit Routing]]: correct attention association, but the recurring retrieval-precision gap now requires concrete retrieve/copy/compare/bind criteria and examples.
- Recorded Mihai's first incremental [[P005 - Mamba]] evaluation answer in [[EV-I-P005-2026-08-18-Q1 - Mamba Fixed-State Retrieval]]: correct compression intuition, with a targeted distinction between raw sequence length and independent-fact retrieval load.
- Filled daily slot 2 with [[P014 - Transformers are SSMs]], directly extending the active P005 Mamba assessment into structured state-space duality, Mamba-2, and fixed-state retrieval limits.
- Verified the SSD equations, Mamba-2 block, MQAR capacity result, matched hybrid comparison, A100 kernel benchmark, and Figure 6 against the primary paper PDF.
- Added [[Structured State Space Duality]] and [[Mamba-2]] as reusable typed nodes and a visually verified original architecture crop.
- Confirmed from [[EV-F-P004-2026-07-19 - FlashAttention Formative Assessment]] that Mihai completed the original FlashAttention evaluation: four open questions, five lesson questions, and the six-part exercise; result 8/20 with targeted gaps.
- Filled daily slot 1 with [[P013 - Online Softmax]] to remediate the recorded exact block-summary rescaling gap.
- Verified Algorithm 3, proof invariant, parallel merge, V100 setup, and scoped speedups against the primary paper.
- Added [[Online Softmax]] as a reusable concept used by FlashAttention and FlashAttention-2.

## 2026-08-17

- Filled daily slot 2 with [[P012 - PagedAttention]], connecting kernel-level FlashAttention optimization to persistent KV-cache memory management in LLM serving.
- Verified Figures 4–5, blockwise attention, block-size tradeoffs, workloads, baselines, and reported throughput against the official paper.
- Added [[PagedAttention]] as a reusable typed method and student-friendly examples to every numbered lesson section.
- Filled daily slot 1 with [[P011 - FlashAttention-2]], following Mihai's request for a FlashAttention recap with the non-repeated direct successor.
- Verified the algorithm, block/warp work partitioning, A100/H100 benchmark settings, GPT training setup, results, and limitations against the official paper PDF.
- Added a visually verified crop of the authors' Figure 3 contrasting split-`K,V` and split-`Q` warp ownership.
- Added [[FlashAttention-2]] as a reusable typed method extending [[FlashAttention]].
- Scoped the headline results to the tested hardware and separated attention-kernel TFLOPs/s from end-to-end model throughput.
- Preserved assessment answers as pending until Mihai answers the five questions and cloud-fog-edge deployment exercise.

## 2026-07-20

- Filled daily slot 1 with [[P010 - Client-Edge-Cloud Hierarchical Federated Learning]], directly addressing recorded uncertainty about hierarchical latency, regional versus global divergence, and controlled aggregation-frequency experiments.
- Verified HierFAVG's two aggregation intervals, weighted regional/cloud averages, convergence guidance, MNIST/CIFAR-10 settings, simulated communication/energy model, and target-accuracy results against the primary arXiv paper.
- Added [[HierFAVG]] as a reusable method and a reconstructed two-clock architecture diagram with explicit provenance.
- Expanded [[P005 - Mamba]] and its classroom lesson with a concept-by-concept example companion covering recurrent state, `A/B/C/Delta`, discretization, LTI versus selectivity, scan composition, GPU memory flow, convolution, gating, residuals, linear scaling, fixed state versus KV cache, and an end-to-end pump-alarm walkthrough.

## 2026-07-19

- Backfilled the historical P001 and P002 assessment chats as [[EV-F-P001-2026-07-19 - Transformer Historical Assessment]] and [[EV-F-P002-2026-07-19 - FedAvg Historical Assessment]], preserving both original **16/20** results and translating their evidence into the current mastery, gap, curriculum, and reassessment system.
- Recorded Mihai's [[P004 - FlashAttention]] assessment as [[EV-F-P004-2026-07-19 - FlashAttention Formative Assessment]]. Preserved the correct I/O/recomputation intuition and scheduled remediation for online softmax, bottleneck diagnosis, exact-versus-sparse semantics, fallbacks, controlled ablations, and hardware-correlated participation.
- Made evaluation persistence universal across scheduled evaluations, lesson assessments, quizzes, discussions, design critiques, transfer checks, and reassessments. Every evaluation event now updates a session note, results ledger, gap register, mastery evidence, curriculum action, and reassessment trigger.
- Backfilled Mihai's [[P003 - FedProx]] formative assessment as [[EV-F-P003-2026-07-19 - FedProx Formative Assessment]], recording strong cloud-fog-edge/fairness transfer and candidate gaps in client-drift reasoning, controlled ablations, and update privacy.
- Filled daily slot 2 with [[P009 - Orca]], rotating from LLM post-training to distributed Transformer inference serving.
- Verified publication metadata, scheduling algorithm, selective-batching tensor flow, memory admission, distributed architecture, hardware, synthetic workloads, baseline, metrics, and results against the official OSDI 2022 paper.
- Added visually verified original crops of the authors' system overview, selective-batching mechanism, and latency-throughput curves.
- Added reusable typed nodes for [[Autoregressive Decoding]], [[KV Cache]], [[Iteration-Level Scheduling]], [[Selective Batching]], [[Model Parallelism]], [[Orca Serving System]], and [[Serving Latency and Throughput]].
- Scoped the 36.9x result to the 175B synthetic trace at matched median normalized latency and separated engine microbenchmark evidence from end-to-end scheduler effects.
- Connected Orca to later PagedAttention/vLLM and Sarathi-Serve work while preserving their later results outside Orca's evidence boundary.
- Preserved assessment answers as pending until Mihai answers the five questions and cloud-fog-edge transport serving exercise.
- Filled daily slot 1 with [[P008 - InstructGPT]], connecting [[P007 - Q-Learning]]'s reward-driven control foundation to landmark LLM post-training.
- Verified publication metadata, the SFT/reward-model/PPO pipeline, equations, data splits, hyperparameters, human-evaluation results, and limitations against the official NeurIPS proceedings paper, arXiv record, and OpenAI publication page.
- Added visually verified original crops of the authors' three-stage RLHF pipeline and human-preference results.
- Added reusable typed nodes for [[Instruction Following]], [[Alignment Tax]], [[Policy Gradient]], [[InstructGPT]], [[Supervised Fine-Tuning]], [[Reward Modeling]], [[Reinforcement Learning from Human Feedback]], [[Proximal Policy Optimization]], [[KL Regularization]], and [[Pretraining Mix]].
- Scoped the headline 1.3B-versus-175B preference result to the studied API prompt distribution and kept preference, truthfulness, harmlessness, bias, and general capability as distinct claims.
- Preserved assessment answers as pending until Mihai answers the five questions and privacy-aware intelligent-transport design exercise.

## 2026-07-18

- Delivered [[P007 - Q-Learning]] as a second explicitly requested on-demand bonus lesson while preserving the automatic `2/2` state in `Today's Lesson.md`.
- Verified metadata, the tabular update, learning-rate conditions, almost-sure convergence theorem, action-replay proof structure, and extensions against the 14-page original paper and Springer record.
- Added visually verified original crops of page 281's Q-learning update and page 282's convergence theorem rather than substituting a generic diagram.
- Added reusable typed nodes for [[Markov Decision Process]], [[Temporal-Difference Learning]], [[Bellman Optimality Equation]], [[Off-Policy Learning]], [[Exploration-Exploitation Tradeoff]], [[Q-Learning]], and [[Q-Learning Convergence]].
- Opened the curriculum's reinforcement-learning lane and connected it to later Double Q-learning, DQN, agents, federated RL, and intelligent edge control while keeping later claims outside the 1992 evidence boundary.
- Preserved the P007 answer key as pending until Mihai answers the five questions and traffic-control design exercise.
- Delivered [[P006 - Lamport Clocks]] as an explicitly requested on-demand bonus lesson after the two automatic daily slots; preserved `Today's Lesson.md` at `2/2` so the interaction gate remains correct.
- Verified the happened-before definition, clock condition, IR1/IR2 rules, total-order construction, mutual-exclusion algorithm, state-machine generalization, failure boundary, anomalous external-order example, and physical-clock theorem against the original eight-page CACM paper.
- Added a visually verified crop of the authors' Figures 1 and 2 showing process/message causality and logical-clock tick lines.
- Added reusable typed nodes for [[Distributed Event Ordering]], [[Happened-Before Relation]], [[Lamport Logical Clock]], [[Lamport Distributed Mutual Exclusion]], and [[State Machine Replication]].
- Marked the curriculum's first pre-2000 foundational distributed-systems selection complete and connected it to federated client ordering and cloud-fog-edge event processing.
- Preserved the P006 answer key as pending until Mihai answers the five questions and applied design exercise.
- Filled daily slot 2 with [[P005 - Mamba]], continuing from exact attention optimization into selective state-space sequence modeling.
- Verified publication metadata, equations, selective-scan mechanism, architecture, experimental setup, results, ablations, and explicit discussion limits against the COLM paper, arXiv record/HTML, and official repository.
- Added a visually verified crop of the authors' Figure 3 and labeled it as a cropped original.
- Added reusable typed nodes for [[State Space Model]], [[Selective State Space Model]], [[Mamba]], and [[Selective Scan]].
- Connected Mamba to [[P001 - Attention Is All You Need]] and contrasted it with [[P004 - FlashAttention]]: model-level linear recurrence versus an exact quadratic attention execution algorithm.
- Recorded the Mamba-2 and Mamba-3 evolution while keeping their later claims separate from the original paper's evidence.
- Preserved assessment answers as pending; Mihai must answer the five questions and intelligent-transport design exercise before explanations are added.
- Added [[Curriculum Strategy]] from Mihai's planning feedback: broadened selection to foundational computer science, distributed systems, reinforcement learning, agents and multi-agent systems, reasoning, LLM training and fine-tuning, transformer infrastructure, distributed inference, constrained Raspberry Pi-class deployment, and critically selected frontier work. Adopted a rolling 5/3/2 exploitation/structured-exploration/frontier portfolio.
- Filled daily slot 1 with [[P004 - FlashAttention]], deliberately broadening from federated optimization to high-impact Transformer systems.
- Verified metadata, algorithms, theorem statements, experimental configurations, results, and limitations against the official NeurIPS proceedings paper, arXiv record, and official repository.
- Added a visually verified crop of the authors' Figure 1 and labeled it as a cropped original.
- Added reusable typed nodes for [[GPU Memory Hierarchy]], [[IO Complexity]], [[FlashAttention]], and [[Long Range Arena]].
- Connected FlashAttention back to [[P001 - Attention Is All You Need]] and contrasted within-device HBM traffic with the cross-device communication concerns in [[P002 - FedAvg]] and [[P003 - FedProx]].
- Preserved assessment answers as hidden/pending; Mihai must answer the five questions and design exercise before explanations are added.

## 2026-07-17

- Increased the daily target to two papers while preserving exactly one full paper per task. `Today's Lesson.md` now tracks two explicit slots, and the first two eligible project tasks fill one slot each.
- Replaced the fixed-time and 30-minute polling approaches with a project-interaction gate in `AGENTS.md`. It creates at most two validated lessons per Bucharest calendar day, one per eligible task, and performs no background checks while Codex is idle.
- Added a two-output delivery contract: canonical Obsidian knowledge note plus full 19-section Codex classroom presentation.
- Added `11 Daily Lessons` with presentation copies for P001, P002, and P003; future runs create one lesson file per paper.
- Added [[Today's Lesson]], [[Daily Lesson Delivery Standard]], and a dedicated conversation-output template.
- Updated both paper-note templates so future notes follow the same numbered teaching structure.
- Promoted [[P003 - FedProx]] from the queue into the current lesson.
- Verified its metadata, algorithm, experiments, and results against the official MLSys paper and arXiv record.
- Added a reconstructed FedProx systems diagram and three spaced-review tasks.
- Preserved P001/P002 as assessment-pending because no Mihai answers are recorded in the vault.
- Set the next-selection policy to alternate focused progression with a broader recent or high-impact ML-systems paper.
- Created the project-scoped Codex automation `daily-ml-paper-learning-vault` for the vault's daily 08:00 lesson. No older local Codex automation record was present to delete.

## 2026-07-16

- Created the Obsidian vault structure in `C:\PersonalWork\DailyLearning`.
- Added dashboard, templates, and starter notes based on the transcript.
- Seeded the first paper note for [[P001 - Attention Is All You Need]].
- Queued [[P002 - FedAvg]] and [[P003 - FedProx]].
- Added a local daily paper config and diagram workflow.
- Added a non-Mermaid SVG diagram asset pattern for [[P001 - Attention Is All You Need]].
- Added operational standards, integration policy, and review workflow notes.
- Added local PowerShell scripts for note creation and vault validation.
- Added a monthly review template and expanded review template expectations.
- Installed the requested Obsidian community plugins into `.obsidian/plugins`.
- Configured vault-level plugin settings for Zotero, Citations, Readwise, Templater, Tasks, and Flashcards.
- Added Dataview dashboards, a Tasks board, import inbox folders, and an Excalidraw working area.
- Added the first scheduled paper review task for [[P001 - Attention Is All You Need]] using the vault Tasks format.
- Promoted [[P002 - FedAvg]] to the active lesson, added three scheduled review tasks, and removed the temporary task line from [[P001 - Attention Is All You Need]].

## Next actions

- Complete the remaining app-side authentication and export steps listed in [[Plugin Runbook]] and [[Task Board]].
- Use `New-PaperNote.ps1` for queued notes or the Templater templates for active note creation inside Obsidian.
- Run `Validate-Vault.ps1` after structural edits or before a weekly review.
