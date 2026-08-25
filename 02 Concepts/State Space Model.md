---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - sequence-modeling
  - recurrence
  - dynamical-systems
related_to:
  - "[[Transformer]]"
extended_by:
  - "[[Selective State Space Model]]"
---

# Definition

A state space model (SSM) represents a sequence through a latent state that evolves over time. In the structured SSM family used by Mamba, a continuous linear system is discretized and evaluated as either a recurrence or, when its dynamics are time-invariant, an equivalent convolution.

# Core mechanism

For input `x_t`, latent state `h_t`, and output `y_t`, the discrete recurrence is

$$
h_t=\bar A h_{t-1}+\bar Bx_t,\qquad y_t=Ch_t.
$$

The hidden state compresses the preceding sequence. Its finite size enables constant-memory autoregressive decoding, but it also creates a memory-selection problem: the model must preserve useful history while discarding irrelevant history.

# Why it matters

SSMs offer a different sequence-model tradeoff from [[Transformer]] attention. Attention retains direct access to prior key/value representations, whereas a recurrent SSM routes history through a fixed-size state. [[Selective State Space Model]] changes the recurrence parameters according to the current input so this compression becomes content-dependent.

# Evidence and papers

[[P005 - Mamba]] reviews structured SSMs and develops an input-dependent selective form. Primary source: [Mamba, Sections 2-3](https://arxiv.org/html/2312.00752#S2).

# Misconceptions

- “State space model” is a broad term across control, statistics, and machine learning; this vault note concerns the structured neural SSM/S4 lineage used in Mamba.
- Linear sequence scaling does not imply that a finite state can retrieve every old item without loss.
- A recurrence can be linear in state while the overall neural block is nonlinear and input-dependent.

# Related nodes

- [[Selective State Space Model]]
- [[Mamba]]
- [[Transformer]]

