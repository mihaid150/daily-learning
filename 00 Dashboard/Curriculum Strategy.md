---
type: index
status: active
updated: 2026-07-19
---

# Curriculum Strategy

## Purpose

Build broad computer-science judgment while developing depth in Mihai's main research interests. Daily lessons should combine exploitation of an evolving technical path with exploration of foundational, adjacent, and emerging work.

## Interest map

### Depth tracks

- Federated, hierarchical, and adaptive learning
- Transformers and ML systems infrastructure
- Distributed inference and resource-aware deployment
- LLM training, post-training, fine-tuning, and evaluation
- Reinforcement learning, reasoning, agents, and multi-agent systems
- Distributed systems, including edge and cloud-fog-edge architectures
- Constrained computing, including Raspberry Pi and similar edge hardware

### Breadth tracks

- Foundational computer-science papers, including older work whose ideas remain reusable
- General papers that improve systems, algorithms, architecture, or research judgment without needing an immediate application
- Influential work from MIT and other relevant universities and research labs; institutional prestige is a discovery signal, never a substitute for paper quality
- Current high-impact or hot-topic papers that reveal where research and industry attention are moving

## Selection portfolio

Use a rolling ten-lesson window rather than forcing every day into the same pattern:

- **5 exploitation lessons:** continue a concept chain or Mihai's core research direction.
- **3 structured exploration lessons:** foundational CS or an adjacent field with durable concepts.
- **2 frontier lessons:** recent, high-impact, or trend-setting work, selected critically rather than by hype alone.

Within each window, aim to include at least one foundational paper published before 2000 and at least one modern paper. Do not choose two consecutive papers from the same narrow subtopic unless the second is needed to resolve a prerequisite or compare competing methods.

## Topic rotation

A default rotation, adjusted by assessment results and useful new work:

1. Core research path: federated, hierarchical, or adaptive learning
2. Foundational computer science or distributed systems
3. Transformers, LLM training, fine-tuning, or reasoning
4. Reinforcement learning, agents, or multi-agent systems
5. ML infrastructure, distributed inference, or constrained-edge deployment
6. Frontier wildcard: a current paper outside the recent narrow sequence

Then repeat with deeper papers and cross-track connections.

## Paper-selection criteria

Score candidates by:

1. enduring conceptual value;
2. connection to existing knowledge and research questions;
3. prerequisite fit at the current stage;
4. quality and strength of evidence;
5. influence on later work;
6. diversity across era, institution, field, and research style;
7. practical or experimental relevance when appropriate; and
8. frontier value for understanding current trends.

University or laboratory affiliation may help discover candidates, but lessons must explain why the work matters independently of its affiliation. Frontier papers must distinguish demonstrated results from popularity, speculation, or marketing.

## Feedback loop

- Assessment performance controls whether the next related lesson deepens, reviews, or changes direction.
- Weekly reviews check the exploitation/exploration balance and identify neglected tracks.
- Monthly reviews revise the portfolio based on Mihai's curiosity, research direction, and emerging gaps.
- Curriculum-planning feedback from Mihai should be recorded here or in linked research-idea notes so it survives across Codex tasks.

## Near-term path

The next sequence should sample these lanes without treating the order as rigid:

- hierarchical federated learning and multi-level aggregation;
- a foundational distributed-systems paper;
- a foundational reinforcement-learning paper;
- LLM post-training or reasoning;
- agents or multi-agent coordination;
- distributed transformer inference;
- constrained inference on Raspberry Pi-class hardware;
- a current frontier paper selected for trend literacy;
- a synthesis lesson connecting these ideas to a feasible experiment.

## Recent portfolio decisions

- [[P010 - Client-Edge-Cloud Hierarchical Federated Learning]] opens the explicit hierarchical-FL lane and supplies a concrete two-clock baseline for comparing direct and multi-tier federation. It also turns P002/P003 assessment gaps into testable interval, grouping, latency, energy, and staleness questions; the next selection should rotate away from another narrow FL paper.

- [[P006 - Lamport Clocks]] fills the structured-exploration and pre-2000 foundational-distributed-systems requirement after the P004/P005 sequence-model systems comparison.
- [[P007 - Q-Learning]] adds the first foundational reinforcement-learning lesson, grounding later agents, multi-agent systems, and adaptive infrastructure in tabular TD control and explicit convergence assumptions.
- [[P008 - InstructGPT]] bridges the new reinforcement-learning foundation to landmark LLM post-training: learned human-preference rewards replace a known environment reward, while PPO, KL control, and pretraining mix expose objective-governance and capability-retention tradeoffs. The next selection should rotate to another lane rather than immediately repeat narrow RLHF optimization.
- [[P009 - Orca]] completes the distributed-transformer-inference lane for this rotation. It connects autoregressive model semantics to iteration-level scheduling, selective batching, persistent KV state, and multi-GPU execution. A later serving lesson can study PagedAttention or prefill/decode disaggregation, but the next daily selection should rotate to hierarchical federated learning, agents, or constrained edge inference.
