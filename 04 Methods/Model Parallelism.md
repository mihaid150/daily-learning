---
type: method
kg_schema: 1
status: seed
review_priority: medium
tags:
  - distributed-ml
  - inference
  - gpu
used_by:
  - "[[P009 - Orca]]"
  - "[[Orca Serving System]]"
related_to:
  - "[[Transformer]]"
  - "[[GPU Memory Hierarchy]]"
---

# Definition

Model parallelism partitions one model's parameters and computation across multiple accelerators because the model does not fit, or does not execute efficiently, on one device.

# Main forms

- **Intra-layer parallelism:** splits matrix operations and parameters within a layer across devices.
- **Inter-layer or pipeline parallelism:** assigns different groups of layers to different devices or workers.

# Why it matters

Serving hundreds-of-billions-parameter models requires coordinating computation, tensor communication, control messages, pipeline occupancy, and persistent KV state across devices.

# Evidence and papers

[[P009 - Orca]] combines both forms and evaluates models up to a 341B-parameter configuration across as many as 32 A100 GPUs. See [Section 4.1 and Table 1](https://www.usenix.org/system/files/osdi22-yu.pdf#page=8).

# Boundaries

- Parallelism makes a model deployable but introduces communication and synchronization.
- More devices do not guarantee proportional speedup.
- Training-optimal partitions are not automatically serving-optimal.

