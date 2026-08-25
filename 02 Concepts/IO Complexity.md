---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - algorithms
  - memory
  - systems
requires:
  - "[[GPU Memory Hierarchy]]"
related_to:
  - "[[Quadratic Attention Complexity]]"
  - "[[FlashAttention]]"
---

# Definition

I/O complexity counts data transfers between levels of a memory hierarchy, rather than counting only arithmetic operations. For a GPU kernel, the relevant traffic may be reads and writes between HBM and on-chip SRAM.

# Why it matters

Wall-clock time is often governed by the scarcest resource. When memory bandwidth is the bottleneck, reducing HBM traffic can matter more than reducing FLOPs.

# Evidence and papers

[[P004 - FlashAttention]] analyzes exact attention using sequence length `N`, head dimension `d`, and SRAM capacity `M`. It reports `Theta(Nd + N^2)` HBM accesses for the standard materialized implementation and `Theta(N^2 d^2 / M)` for FlashAttention under the paper's memory model. See [Theorem 2 in the official paper](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=5).

# Misconceptions

- I/O complexity is not internet or network I/O in this paper.
- Lower I/O complexity does not automatically mean lower FLOP complexity.
- An asymptotic bound does not predict an exact speedup without hardware and workload details.

# Related concepts

- [[GPU Memory Hierarchy]]
- [[Quadratic Attention Complexity]]
- [[FlashAttention]]

