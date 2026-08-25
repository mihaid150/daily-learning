---
type: method
kg_schema: 1
status: seed
review_priority: high
tags:
  - inference-serving
  - scheduling
  - transformers
introduced_by:
  - "[[P009 - Orca]]"
requires:
  - "[[Autoregressive Decoding]]"
  - "[[KV Cache]]"
used_by:
  - "[[Orca Serving System]]"
related_to:
  - "[[Selective Batching]]"
---

# Definition

Iteration-level scheduling lets the serving scheduler reconsider the active request batch after each model iteration rather than holding one batch fixed until every request finishes.

# Mechanism

Completed requests leave immediately, newly arrived requests may join after the current iteration, and unfinished requests remain eligible. Orca combines this flexibility with per-request KV state and memory-aware admission.

# Why it matters

It avoids wasted work for early-finished requests and long queueing delays for late arrivals, two problems caused by request-level scheduling of variable-length generation.

# Evidence and papers

Introduced by [[P009 - Orca]]. See the authors' [system overview and description](https://www.usenix.org/system/files/osdi22-yu.pdf#page=6).

# Failure modes

- Very large or compute-heavy prompt-processing iterations can still delay active decodes.
- Scheduling overhead occurs every iteration.
- Fairness, priority, preemption, and tail-latency objectives require policies beyond simple FCFS.
- Memory-aware admission can become conservative when maximum output lengths are overestimated.

