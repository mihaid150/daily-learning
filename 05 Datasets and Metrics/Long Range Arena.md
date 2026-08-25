---
type: dataset-metric
kg_schema: 1
status: seed
review_priority: medium
tags:
  - benchmark
  - long-context
  - transformer
used_by:
  - "[[P004 - FlashAttention]]"
related_to:
  - "[[Quadratic Attention Complexity]]"
---

# Definition

Long Range Arena (LRA) is a benchmark suite for evaluating sequence models on long inputs. Tasks used in the FlashAttention paper include ListOps, byte-level text classification, document retrieval, image classification, and Pathfinder; sequence lengths vary from roughly 1K to 4K in the main suite, with Path-X testing 16K inputs.

# Why it matters

LRA combines predictive quality with workloads that stress long-range computation. Its accuracy is sensitive to tuning, so runtime and quality should be reported together and comparisons should use matched settings.

# Evidence and papers

[[P004 - FlashAttention]] follows the LRA experimental settings from prior work and reports accuracy, throughput, and training time. The paper explicitly warns that LRA accuracy is highly tuning-dependent. See [Section 4.1 and Table 3](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=7).

# Metrics

- Task accuracy and average accuracy.
- Training-time or throughput speedup under matched model settings.
- Feasibility at very long sequence lengths such as Path-X and Path-256.

# Related concepts

- [[Quadratic Attention Complexity]]
- [[FlashAttention]]

