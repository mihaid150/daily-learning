---
type: dataset-metric
kg_schema: 1
status: seed
review_priority: high
tags:
  - inference-serving
  - latency
  - throughput
used_by:
  - "[[P009 - Orca]]"
  - "[[Orca Serving System]]"
related_to:
  - "[[Autoregressive Decoding]]"
---

# Definition

Serving latency measures how long a request or token waits for and receives computation. Throughput measures completed work per unit time, such as requests or tokens per second.

# LLM-serving variants

- **End-to-end latency:** arrival to completion.
- **Time to first token:** arrival to first generated token.
- **Inter-token latency:** delay between successive generated tokens.
- **Normalized latency:** latency divided by generated-token count.
- **Tail latency:** a high percentile such as p95 or p99.
- **Throughput:** requests per second or tokens per second.

# Why it matters

Batching can increase throughput while also delaying an individual request. A serving design must therefore compare latency and throughput at matched service levels rather than reporting either in isolation.

# Evidence and papers

[[P009 - Orca]] reports median end-to-end latency normalized by generated tokens against request throughput on synthetic traces. See [Figure 10](https://www.usenix.org/system/files/osdi22-yu.pdf#page=12).

# Boundaries

- Median latency hides tail behavior.
- Requests per second is sensitive to prompt and output-length distributions.
- Normalization can hide user-visible total waiting time for long requests.
- Cross-paper throughput comparisons are invalid without aligning model, hardware, workload, precision, and service-level constraints.

