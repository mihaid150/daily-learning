---
type: architecture
kg_schema: 1
status: seed
review_priority: high
tags:
  - language-models
  - instruction-tuning
  - rlhf
introduced_by:
  - "[[P008 - InstructGPT]]"
uses:
  - "[[Transformer]]"
  - "[[Supervised Fine-Tuning]]"
  - "[[Reinforcement Learning from Human Feedback]]"
  - "[[Reward Modeling]]"
  - "[[Proximal Policy Optimization]]"
  - "[[KL Regularization]]"
  - "[[Pretraining Mix]]"
addresses:
  - "[[Instruction Following]]"
  - "[[Alignment Tax]]"
---

# Definition

InstructGPT is the family of GPT-3-based policies produced by supervised demonstrations followed by reward-model-guided PPO. In the paper, “InstructGPT” normally refers to the PPO-ptx variant that also mixes pretraining gradients into RL updates.

# Pipeline

1. GPT-3 pretrained model;
2. supervised fine-tuning on labeler demonstrations;
3. 6B reward model trained on labeler rankings;
4. PPO optimization with a per-token KL penalty; and
5. pretraining-gradient mix to reduce capability regressions.

# Why it matters

The architecture demonstrates that post-training data and objectives can affect user-perceived behavior more than a 100-fold parameter-count difference on the studied prompt distribution.

# Evidence and papers

Introduced by [[P008 - InstructGPT]]; see [Figure 2 in the NeurIPS paper](https://proceedings.neurips.cc/paper_files/paper/2022/hash/b1efde53be364a73914f58805a001731-Paper-Conference.pdf#page=3).

# Boundaries

- It aligns to a specific human reference group and data pipeline, not universal values.
- The models remain capable of hallucination, bias, toxicity, and harmful instruction following.
- The proprietary data/model setting limits independent reproduction.

# Related nodes

- [[Transformer]]
- [[Instruction Following]]
- [[Reinforcement Learning from Human Feedback]]
- [[Alignment Tax]]
- [[P008 - InstructGPT]]

