---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - language-models
  - post-training
  - imitation-learning
used_by:
  - "[[P008 - InstructGPT]]"
  - "[[InstructGPT]]"
  - "[[Reinforcement Learning from Human Feedback]]"
related_to:
  - "[[Instruction Following]]"
---

# Definition

Supervised fine-tuning (SFT) continues training a pretrained model on curated input-output demonstrations using a supervised likelihood objective.

# Role in InstructGPT

Labelers wrote desired responses to prompts. The resulting demonstrations trained an initial instruction-following policy and supplied the initialization for later reward-model and PPO stages.

# Why it matters

SFT places the policy in a useful behavioral region before reinforcement learning. It is both a baseline and a stabilizing initialization; RLHF is not trained from the raw pretrained model alone.

# Evidence and papers

Used in Step 1 of [[P008 - InstructGPT]]; see [Figure 2 and Section 3.1](https://arxiv.org/pdf/2203.02155#page=3).

# Related nodes

- [[Instruction Following]]
- [[Reward Modeling]]
- [[Reinforcement Learning from Human Feedback]]
- [[InstructGPT]]

