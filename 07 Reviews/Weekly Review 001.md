---
type: weekly-review
status: draft
week_id: 001
date:
papers:
  - "[[P001 - Attention Is All You Need]]"
  - "[[P002 - FedAvg]]"
  - "[[P003 - FedProx]]"
  - "[[P004 - FlashAttention]]"
  - "[[P005 - Mamba]]"
  - "[[P006 - Lamport Clocks]]"
  - "[[P007 - Q-Learning]]"
  - "[[P008 - InstructGPT]]"
  - "[[P009 - Orca]]"
average_score:
---

# Papers studied

- [[P001 - Attention Is All You Need]]
- [[P002 - FedAvg]]
- [[P003 - FedProx]]
- [[P004 - FlashAttention]]
- [[P005 - Mamba]]
- [[P006 - Lamport Clocks]]
- [[P007 - Q-Learning]]
- [[P008 - InstructGPT]]
- [[P009 - Orca]]

# Average score

Pending.

# Strongest topics

Pending.

# Persistent misconceptions

Pending.

# Comparison table

Add after more than one paper has been assessed.

# Evolution map

- [[Transformer]] -> later efficient attention papers
- [[P001 - Attention Is All You Need]] -> [[P004 - FlashAttention]] -> FlashAttention-2/3 hardware co-design
- [[P001 - Attention Is All You Need]] -> [[P004 - FlashAttention]] versus [[P005 - Mamba]] -> Mamba-2/3 structured sequence operators
- [[FedAvg]] -> [[FedProx]] -> [[Hierarchical Federated Learning]]
- [[Happened-Before Relation]] -> [[Lamport Logical Clock]] -> [[State Machine Replication]] -> snapshots/consensus
- [[Temporal-Difference Learning]] -> [[Q-Learning]] -> Double Q-learning / DQN -> distributed and multi-agent RL
- [[P007 - Q-Learning]] -> [[Policy Gradient]] -> [[Proximal Policy Optimization]] -> [[P008 - InstructGPT]]
- [[P001 - Attention Is All You Need]] -> GPT-3 pretraining -> [[Supervised Fine-Tuning]] -> [[Reward Modeling]] -> [[Reinforcement Learning from Human Feedback]] -> [[InstructGPT]]
- [[P001 - Attention Is All You Need]] -> [[Autoregressive Decoding]] -> [[KV Cache]] -> [[Iteration-Level Scheduling]] + [[Selective Batching]] -> [[Orca Serving System]] -> PagedAttention / prefill-decode-aware serving

# Cumulative questions

Add after the first full review cycle.

# Cross-paper system design exercise

Design a deployment path that connects transformer computation constraints, distributed causal ordering, and cloud-fog-edge federated system design.
