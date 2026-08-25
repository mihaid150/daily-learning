---
type: architecture
kg_schema: 1
status: active
introduced_by: "[[P014 - Transformers are SSMs]]"
requires:
  - "[[Structured State Space Duality]]"
extends:
  - "[[Mamba]]"
uses:
  - "[[State Space Model]]"
related_to:
  - "[[Selective Scan]]"
---

# Mamba-2

Mamba-2 combines an SSD sequence mixer with a parallelized Mamba block. It produces the input-dependent `A`, `B`, `C`, and `X` branches together, adds normalization around the sequence mixer, supports larger state dimensions efficiently, and maps naturally to tensor and sequence parallelism.

The architecture retains a fixed recurrent state at inference. It improves capacity and execution efficiency but does not eliminate the information bottleneck caused by compressing an unbounded history into finite state.

Primary source: [Dao and Gu, 2024](https://arxiv.org/abs/2405.21060).
