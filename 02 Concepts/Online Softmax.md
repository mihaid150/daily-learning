---
type: concept
kg_schema: 1
status: seed
requires:
  - "[[Self-Attention]]"
introduced_by:
  - "[[P013 - Online Softmax]]"
used_by:
  - "[[P004 - FlashAttention]]"
  - "[[P011 - FlashAttention-2]]"
related_to:
  - "[[IO Complexity]]"
---

# Definition

Online softmax computes a stable running maximum and exponential normalizer in one pass, rescaling accumulated statistics whenever a larger maximum appears.

# Merge rule

For summaries `(m_a,d_a)` and `(m_b,d_b)`, let `m=max(m_a,m_b)` and merge

$$d=e^{m_a-m}d_a+e^{m_b-m}d_b.$$

This associative and commutative operation permits parallel reductions and blockwise exact softmax.

# Why it matters

It reduces memory accesses for softmax and supplies the normalization mechanism later used by FlashAttention to combine separately processed score tiles exactly.

