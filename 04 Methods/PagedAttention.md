---
type: method
kg_schema: 1
status: seed
requires:
  - "[[KV Cache]]"
introduced_by:
  - "[[P012 - PagedAttention]]"
addresses:
  - "[[Serving Latency and Throughput]]"
related_to:
  - "[[FlashAttention-2]]"
---

# Definition

PagedAttention stores each request's logically contiguous KV cache in fixed-size, potentially non-contiguous physical GPU-memory blocks, using block tables analogous to virtual-memory page tables.

# Mechanism

The serving system allocates blocks on demand, translates logical KV-block positions through a block table, and supports copy-on-write sharing for parallel decoding branches.

# Why it matters

It reduces reserved memory, external fragmentation, internal fragmentation, and duplicated KV state, allowing larger batches and higher LLM-serving throughput.

# Evidence

Introduced by [[P012 - PagedAttention]] in SOSP 2023. [Official ACM record](https://doi.org/10.1145/3600006.3613165) and [arXiv](https://arxiv.org/abs/2309.06180).

# Failure modes

Small blocks reduce waste but enlarge block tables and increase scheduling/kernel overhead. Paging also requires specialized attention kernels and does not reduce the model weights or per-token KV-cache size.

