---
type: architecture
kg_schema: 1
status: seed
review_priority: high
tags:
  - inference-serving
  - transformer
  - distributed-systems
introduced_by:
  - "[[P009 - Orca]]"
uses:
  - "[[Transformer]]"
  - "[[Autoregressive Decoding]]"
  - "[[KV Cache]]"
  - "[[Iteration-Level Scheduling]]"
  - "[[Selective Batching]]"
  - "[[Model Parallelism]]"
  - "[[Serving Latency and Throughput]]"
related_to:
  - "[[GPU Memory Hierarchy]]"
---

# Definition

Orca is a distributed serving architecture for autoregressive Transformer models. It coordinates an endpoint, request pool, iteration-level scheduler, distributed execution engine, per-request KV manager, and model-parallel workers.

# Pipeline

1. Requests enter the request pool.
2. The scheduler selects a memory-feasible FCFS batch.
3. The execution engine runs one model iteration.
4. Selective batching groups compatible non-attention computation and isolates request-specific attention.
5. Generated tokens and completion state return to the scheduler.
6. Finished requests leave; new requests may join the next iteration.

# Distributed design

Orca separates CPU-oriented control messages from GPU tensor traffic, uses intra-layer and inter-layer parallelism, and pipelines batches across workers.

# Evidence and papers

Introduced by [[P009 - Orca]] at OSDI 2022. Primary source: [USENIX paper page](https://www.usenix.org/conference/osdi22/presentation/yu).

# Boundaries

- The evaluation used synthetic arrival traces and no real language-model checkpoints or output text.
- The paper does not evaluate output quality, production tail latency, multi-tenancy isolation, or modern paged KV-cache management.
- The tight scheduler-engine integration weakens abstraction boundaries.

