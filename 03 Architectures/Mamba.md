---
type: architecture
kg_schema: 1
status: seed
review_priority: high
tags:
  - sequence-modeling
  - state-space-model
  - recurrent
  - long-context
requires:
  - "[[Selective State Space Model]]"
  - "[[Selective Scan]]"
introduced_by:
  - "[[P005 - Mamba]]"
contrasts_with:
  - "[[Transformer]]"
related_to:
  - "[[FlashAttention]]"
---

# Mamba

Mamba is an attention-free, fully recurrent sequence architecture introduced in [[P005 - Mamba]]. It combines a gated projection path, a short local convolution, and a [[Selective State Space Model]] into one homogeneous block, repeated with normalization and residual connections.

# Architecture

The paper combines the sequence-mixing path of H3 with the gated MLP pattern used in modern Transformers. Its experiments fix the inner expansion factor to `E=2`, use SiLU/Swish activations, and match Transformer parameter counts by stacking two Mamba blocks for each conventional attention-plus-MLP pair.

# Computational profile

- Training computation and memory scale linearly with sequence length for the selective recurrence.
- Autoregressive inference retains a fixed recurrent state rather than a context-growing KV cache.
- Decoding still takes one sequential update per generated token; “constant time per step” is not constant total generation time.

# Why it matters

Mamba is a prominent attempt to recover content-dependent sequence modeling without [[Self-Attention]]. It turns [[State Space Model]] research from a mostly continuous-signal architecture family into a credible language-model alternative at the small-to-medium scales evaluated in the original paper.

# Evidence and papers

Introduced and evaluated across language, DNA, and audio in [[P005 - Mamba]]. Primary source: [COLM 2024 paper](https://openreview.net/pdf?id=tEYskw1VY2), [arXiv](https://arxiv.org/abs/2312.00752), and [official code](https://github.com/state-spaces/mamba).

# Boundaries

- The original paper evaluates models only up to about 3B parameters and explicitly leaves larger-scale behavior open.
- It does not establish Transformer-style prompting, instruction tuning, RLHF, or every downstream affordance.
- Hardware benefits depend on an efficient [[Selective Scan]] implementation.

# Related nodes

- [[Selective State Space Model]]
- [[Selective Scan]]
- [[Transformer]]
- [[FlashAttention]]

