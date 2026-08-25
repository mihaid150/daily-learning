---
type: evaluation-calendar
status: active
timezone: Europe/Bucharest
cycle_start: 2026-07-19
updated: 2026-07-19
---

# Evaluation Calendar

## Selection rule for a new evaluation task

1. Select the earliest incomplete evaluation whose date is today or earlier.
2. If none is due, check the topic-coherence triggers below.
3. Run at most one substantial evaluation per task unless Mihai explicitly asks for more.
4. If a paper required by an evaluation has not been completed, move the evaluation to the first suitable date after completion and record why.
5. Mark an evaluation complete only after feedback, gap diagnosis, results logging, and curriculum recommendation are finished.

## Initial cycle based on P001–P009

| ID | Date | Status | Type | Scope | Primary objective |
|---|---|---|---|---|---|
| EV001 | 2026-07-19 | due | Baseline reconstruction and concept map | [[P001 - Attention Is All You Need]] through [[P009 - Orca]] | Establish a no-notes baseline; identify which papers are merely recognized versus reconstructable; map the strongest and weakest cross-paper links. |
| EV002 | 2026-07-21 | scheduled | E2 paper-pair comparison | [[P002 - FedAvg]], [[P003 - FedProx]] | Explain statistical and systems heterogeneity; decide conditionally when the proximal term helps and what evidence is still missing. |
| EV003 | 2026-07-24 | scheduled | E3 integration + E4 technical autopsy | [[P001 - Attention Is All You Need]], [[P004 - FlashAttention]], [[P005 - Mamba]], [[P009 - Orca]] | Separate model architecture, execution algorithm, and serving scheduler; diagnose why theoretical efficiency may not yield end-to-end latency gains. |
| EV004 | 2026-07-27 | scheduled | E2 comparison + transfer | [[P007 - Q-Learning]], [[P008 - InstructGPT]] | Compare environment reward with learned preference reward, value-based with policy-gradient optimization, and convergence with objective validity. |
| EV005 | 2026-07-30 | scheduled | E1 delayed reconstruction + E4 technical autopsy | [[P006 - Lamport Clocks]], [[P009 - Orca]] | Reconstruct causal ordering and test whether it is being confused with wall-clock order inside a distributed inference scenario. |
| EV006 | 2026-08-03 | scheduled | E3 multi-track synthesis | P001–P009, emphasizing P002, P003, P006, P007, P008, and P009 | Design a privacy-aware cloud–fog–edge learning and inference system with event ordering, adaptive decisions, stakeholder objectives, and explicit evidence boundaries. |
| EV007 | trigger-based | waiting-for-coherence | E5 literature-gap analysis | First cluster to reach the readiness rule below | Build a taxonomy, identify a candidate gap, and try to disprove it before proposing solutions. |
| EV008 | after EV007 | blocked-by-EV007 | E6 solution analysis | Validated gap from EV007 | Compare three solution families and select pursue, feasibility test, monitor, or reject. |
| EV009 | after EV008 | blocked-by-EV008 | E7 proposal and oral defense | Best surviving solution from EV008 | Produce and defend a falsifiable, resource-aware research proposal. |

## EV001 baseline structure

EV001 is intentionally broad but shallow. It should not repeat all paper assessments.

1. Closed-note: write one sentence for the problem and one for the mechanism of each P001–P009.
2. Assign confidence 0–100 to every paper reconstruction.
3. Draw or describe a concept map containing at least eight justified edges.
4. Select the three weakest reconstructions and answer targeted follow-ups.
5. Classify each paper as recognized, reconstructed, applied, or higher.
6. Use the outcome to adjust EV002–EV006 without deleting their intended curriculum coverage.

## Topic-coherence triggers for future papers

Evaluate these rules whenever a new paper is added:

### Federated and hierarchical learning

- Current core: P002, P003.
- Run comparison now through EV002.
- Trigger E3 when a hierarchical, personalized, adaptive, asynchronous, or privacy-focused FL paper is added.
- Trigger E5 after at least four papers covering at least two distinct solution families.

### Sequence models, inference, and ML systems

- Current core: P001, P004, P005, P009.
- Run integration/autopsy through EV003.
- Add a focused comparison when a distributed inference, KV-cache, quantization, speculative decoding, or constrained-device paper arrives.
- This cluster is already large enough for E5, but perform EV003 first so the gap analysis rests on demonstrated integration.

### Reinforcement learning, agents, and post-training

- Current core: P007, P008.
- Run comparison/transfer through EV004.
- Trigger E3 when a DQN, PPO, DPO, reward-modeling, agent, or multi-agent paper is added.
- Trigger E5 after at least four papers representing value-based learning, policy optimization, and preference/alignment evaluation.

### Distributed systems

- Current core: P006, with P009 as an applied bridge.
- Run delayed transfer through EV005.
- Trigger a paper-pair comparison when consensus, snapshots, replication, distributed scheduling, or fault tolerance is added.
- Do not claim topic-level literature gaps until at least three foundational or competing distributed-systems perspectives are present.

### Constrained edge and cloud–fog–edge deployment

- Current evidence is distributed across P002, P003, P004, P005, and P009 but lacks a dedicated constrained-device paper.
- EV006 may expose requirements and knowledge gaps, but must not treat this as a mature cluster.
- Trigger E3 immediately after the first dedicated Raspberry Pi–class, edge-inference, energy-aware, or hierarchical deployment paper.

## Rolling insertion rules

When a future paper is completed:

- schedule E1 reconstruction 3–7 days later if its topic is new or its difficulty is advanced;
- schedule E2 after the second directly comparable paper;
- schedule E3 or E4 after the third useful connection or when a real cross-track problem becomes solvable;
- schedule E5 at coherent topic closure, not at month end;
- schedule E6 immediately after a defensible gap survives adversarial checking;
- schedule E7 only after solution comparison;
- schedule E8 when at least three tracks have reached integrated or critiqued mastery.

Avoid placing major evaluations on consecutive days. Prefer two to four days between substantial sessions, with targeted reassessments inserted only when evidence requires them.

