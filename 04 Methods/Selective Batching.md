---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - inference-serving
  - batching
  - transformer
introduced_by:
  - "[[P009 - Orca]]"
requires:
  - "[[Self-Attention]]"
  - "[[KV Cache]]"
used_by:
  - "[[Orca Serving System]]"
related_to:
  - "[[Iteration-Level Scheduling]]"
  - "[[GPU Memory Hierarchy]]"
---

# Definition

Selective batching batches operations that can process flattened tokens together while splitting requests for operations whose tensor shapes or semantics remain request-specific.

# Orca mechanism

Orca flattens ready tokens into a shared tensor for parameterized non-attention operations such as linear layers. It splits the tensor before attention, performs attention separately against each request's own KV state, then merges the results for later operations.

# Why it matters

Requests at different token positions cannot use conventional whole-request batching, but the expensive model-parameter reads of linear layers can still be amortized across their ready tokens.

# Evidence and papers

Introduced by [[P009 - Orca]]. See the authors' [Figure 5](https://www.usenix.org/system/files/osdi22-yu.pdf#page=7).

# Failure modes

- Unbatched attention can become more expensive for long contexts or different hardware.
- Split/merge and per-request kernel-launch overheads may dominate for small models or light loads.
- The profitable operation boundary depends on model architecture and kernel implementation.

