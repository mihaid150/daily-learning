---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - gpu
  - memory
  - systems
requires:
  - "[[Cloud-Fog-Edge Architecture]]"
related_to:
  - "[[IO Complexity]]"
  - "[[FlashAttention]]"
---

# Definition

A GPU memory hierarchy places a small, fast on-chip memory such as registers and SRAM/shared memory close to compute units, while much larger but slower high-bandwidth memory (HBM) stores model tensors. Host DRAM is larger again and separated by a slower interconnect.

# Why it matters

Kernel runtime can be limited by data movement rather than arithmetic. An algorithm that performs more floating-point operations can therefore run faster if it substantially reduces transfers between HBM and on-chip memory.

# Evidence and papers

[[P004 - FlashAttention]] makes this hierarchy explicit and reorganizes exact attention so the quadratic attention matrix is never materialized in HBM. See the [official NeurIPS paper](https://proceedings.neurips.cc/paper_files/paper/2022/hash/67d57c32e20fd0a7a302cb81d36e40d5-Abstract.html).

# Misconceptions

- HBM is not the same as on-chip SRAM.
- High peak FLOPs do not imply an operation is compute-bound.
- Avoiding an intermediate in HBM does not necessarily reduce the mathematical FLOP complexity.

# Related concepts

- [[IO Complexity]]
- [[FlashAttention]]
- [[Cloud-Fog-Edge Architecture]]

