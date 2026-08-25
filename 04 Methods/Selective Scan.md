---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - state-space-model
  - gpu
  - parallel-scan
  - kernel-fusion
requires:
  - "[[GPU Memory Hierarchy]]"
  - "[[IO Complexity]]"
introduced_by:
  - "[[P005 - Mamba]]"
used_by:
  - "[[Mamba]]"
related_to:
  - "[[FlashAttention]]"
---

# Definition

Selective scan is Mamba's hardware-aware implementation of an input-dependent state-space recurrence. It uses a work-efficient parallel scan, kernel fusion, and backward recomputation while avoiding materialization of the expanded `batch x length x channels x state` tensor in GPU HBM.

# Mechanism

The kernel loads compact SSM parameters from HBM into fast SRAM, discretizes them and evaluates the recurrence on-chip, and writes only sequence outputs back to HBM. Intermediate states needed for gradients are recomputed during the backward pass instead of being stored across the full sequence.

# Why it matters

Making SSM parameters token-dependent destroys the fixed-convolution computation path that made earlier LTI SSMs fast. Selective scan recovers practical parallel training while retaining a content-dependent recurrence and linear scaling in sequence length.

# Evidence and papers

Introduced in [[P005 - Mamba]]. In the authors' A100 benchmarks, the fused scan becomes faster than FlashAttention-2 beyond sequence length 2K for the tested scan shape and is reported as 20-40x faster than a standard PyTorch scan. These are implementation- and context-specific results, not universal crossover points. Primary source: [Sections 3.3 and 4.5](https://arxiv.org/html/2312.00752#S3.SS3).

# Failure modes

- Performance depends on custom accelerator kernels, state size, shape, precision, and memory hierarchy.
- A parallel prefix scan reduces training span but does not turn autoregressive decoding into a non-causal computation.
- Linear asymptotics do not guarantee lower latency for short sequences or on unsupported devices.

# Typed relationships

- Requires [[GPU Memory Hierarchy]] and [[IO Complexity]].
- Is used by [[Mamba]].
- Shares kernel-fusion and recomputation principles with [[FlashAttention]].

