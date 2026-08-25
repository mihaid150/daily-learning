---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - transformer
  - attention
  - gpu
  - work-partitioning
requires:
  - "[[FlashAttention]]"
extends:
  - "[[FlashAttention]]"
introduced_by:
  - "[[P011 - FlashAttention-2]]"
related_to:
  - "[[GPU Memory Hierarchy]]"
---

# Definition

FlashAttention-2 is an exact dense-attention GPU algorithm that retains FlashAttention's tiling, online softmax, and recomputation while improving work partitioning across thread blocks and warps.

# Mechanism

It reduces non-matrix-multiplication operations, parallelizes long sequences across additional thread blocks, and partitions query rows across warps so each warp can produce its own output slice without a cross-warp reduction through shared memory.

# Why it matters

The method shows that eliminating quadratic HBM intermediates is only the first optimization layer: occupancy, warp communication, register pressure, and the ratio of Tensor Core work to scalar work still determine realized throughput.

# Evidence and papers

Introduced by [[P011 - FlashAttention-2]] at ICLR 2024 and explicitly extending [[FlashAttention]]. Primary sources: [arXiv:2307.08691](https://arxiv.org/abs/2307.08691), [official PDF](https://tridao.me/publications/flash2/flash2.pdf), and [official implementation](https://github.com/Dao-AILab/flash-attention).

# Failure modes

- Oversized tiles increase register pressure, can spill registers, or exceed shared memory.
- Gains depend on GPU, sequence length, head dimension, mask, precision, and batch/head parallelism.
- Exact dense arithmetic remains quadratic in sequence length.
- The paper's strongest controlled evidence is on A100 GPUs; portability is not automatic.

