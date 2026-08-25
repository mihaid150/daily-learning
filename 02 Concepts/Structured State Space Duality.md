---
type: concept
kg_schema: 1
status: active
introduced_by: "[[P014 - Transformers are SSMs]]"
requires:
  - "[[State Space Model]]"
related_to:
  - "[[Selective State Space Model]]"
  - "[[Self-Attention]]"
---

# Structured State Space Duality

Structured State Space Duality (SSD) identifies sequence transformations that can be expressed both as a recurrent state-space computation and as multiplication by a structured, semiseparable matrix. The recurrent form supports linear-time autoregressive inference; the block-matrix form exposes GPU-friendly matrix multiplications for parallel training.

SSD does not make a finite-state recurrence equivalent to arbitrary softmax attention. Its attention-like dual uses a finite feature map plus an input-dependent semiseparable decay mask.

Primary source: [Dao and Gu, 2024](https://arxiv.org/abs/2405.21060).
