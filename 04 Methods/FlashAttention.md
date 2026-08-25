---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - transformer
  - attention
  - gpu
  - kernel-optimization
requires:
  - "[[Self-Attention]]"
  - "[[GPU Memory Hierarchy]]"
  - "[[IO Complexity]]"
addresses:
  - "[[Quadratic Attention Complexity]]"
introduced_by:
  - "[[P004 - FlashAttention]]"
related_to:
  - "[[Transformer]]"
---

# Definition

FlashAttention is an I/O-aware algorithm and fused GPU kernel for computing exact dense attention without materializing the full `N x N` score or probability matrices in HBM.

# Mechanism

It tiles `Q`, `K`, and `V` into blocks that fit in on-chip SRAM, uses an online numerically stable softmax to combine blocks exactly, fuses masking, softmax, dropout, and matrix multiplication, and recomputes attention blocks during backpropagation instead of loading a saved quadratic intermediate.

# Why it matters

The method preserves the dense attention function while reducing HBM traffic and additional memory from quadratic to linear in sequence length. Dense arithmetic remains quadratic.

# Evidence and papers

Introduced by [[P004 - FlashAttention]] at NeurIPS 2022. Primary sources: [official proceedings](https://proceedings.neurips.cc/paper_files/paper/2022/hash/67d57c32e20fd0a7a302cb81d36e40d5-Abstract.html), [arXiv](https://arxiv.org/abs/2205.14135), and [official implementation](https://github.com/Dao-AILab/flash-attention).

# Failure modes

- Speedups are hardware-, shape-, mask-, precision-, and kernel-dependent.
- Custom low-level kernels require substantial engineering and portability work.
- Exact dense FlashAttention does not remove the `O(N^2 d)` arithmetic cost.
- Block-sparse FlashAttention is approximate and depends on a suitable sparsity pattern.

# Typed relationships

- Requires [[Self-Attention]], [[GPU Memory Hierarchy]], and [[IO Complexity]].
- Addresses the memory and data-movement side of [[Quadratic Attention Complexity]].
- Was introduced by [[P004 - FlashAttention]].

