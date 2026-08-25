---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - inference
  - language-models
  - generation
required_by:
  - "[[P009 - Orca]]"
  - "[[Iteration-Level Scheduling]]"
related_to:
  - "[[Transformer]]"
  - "[[KV Cache]]"
---

# Definition

Autoregressive decoding generates an output sequence one token at a time. Each new token is conditioned on the prompt and all preceding generated tokens.

# Why it matters

A request therefore executes the model repeatedly rather than once. Requests can have different prompt lengths and stop after different numbers of iterations, making fixed request-level batches inefficient.

# Evidence and papers

[[P009 - Orca]] treats each full model pass that generates one token as an iteration and schedules at that granularity. See the [official OSDI 2022 paper](https://www.usenix.org/conference/osdi22/presentation/yu).

# Boundaries

- The prompt-processing or initiation phase can process multiple prompt tokens together.
- The incremental phase normally processes one new token per request per iteration.
- Autoregressive decoding describes a dependency structure, not a particular sampling algorithm.

# Related nodes

- [[Transformer]]
- [[KV Cache]]
- [[Iteration-Level Scheduling]]

