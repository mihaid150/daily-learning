---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - transformer
  - inference
  - gpu-memory
used_by:
  - "[[P009 - Orca]]"
  - "[[Orca Serving System]]"
related_to:
  - "[[Self-Attention]]"
  - "[[GPU Memory Hierarchy]]"
  - "[[Autoregressive Decoding]]"
---

# Definition

A key-value cache stores the attention keys and values computed for preceding tokens so autoregressive decoding can reuse them instead of recomputing the entire prefix at every iteration.

# Why it matters

KV-cache memory grows with sequence length and remains live for the request's lifetime. It therefore limits concurrent batch size and makes admission, reservation, fragmentation, and eviction important serving-system concerns.

# Evidence and papers

[[P009 - Orca]] maintains per-request keys and values in an Attention K/V manager and reserves capacity before admitting a new request. See [Figure 5 and Section 4.2](https://www.usenix.org/system/files/osdi22-yu.pdf#page=7).

# Boundaries

- A KV cache saves recomputation but consumes persistent accelerator memory.
- Its size depends on architecture, precision, layer count, sequence length, and the number of key/value heads.
- A cache does not remove the token-by-token dependency of autoregressive generation.

# Related nodes

- [[Self-Attention]]
- [[GPU Memory Hierarchy]]
- [[Autoregressive Decoding]]

