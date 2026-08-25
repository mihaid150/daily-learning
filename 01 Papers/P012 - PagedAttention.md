---
id: P012
type: paper
kg_schema: 1
title: "Efficient Memory Management for Large Language Model Serving with PagedAttention"
short_title: PagedAttention
authors: [Woosuk Kwon, Zhuohan Li, Siyuan Zhuang, Ying Sheng, Lianmin Zheng, Cody Hao Yu, Joseph E. Gonzalez, Hao Zhang, Ion Stoica]
year: 2023
venue: SOSP
status: lesson-created
date_studied: 2026-08-17
difficulty: intermediate-advanced
score:
paper_type: landmark-systems
topics: [llm-serving, kv-cache, memory-management, paging, continuous-batching]
zotero_key:
doi: "10.1145/3600006.3613165"
previous_paper: "[[P011 - FlashAttention-2]]"
next_paper: "[[P013 - Online Softmax]]"
requires:
  - "[[KV Cache]]"
  - "[[Autoregressive Decoding]]"
  - "[[P009 - Orca]]"
introduces:
  - "[[PagedAttention]]"
addresses:
  - "[[Serving Latency and Throughput]]"
uses:
  - "[[Iteration-Level Scheduling]]"
related_to:
  - "[[FlashAttention-2]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P012/P012-fig01-original-system-and-pagedattention.png"
review_1: 2026-08-18
review_2: 2026-08-24
review_3: 2026-09-16
---

# Central idea

## 1) Paper identification and why it matters

*Efficient Memory Management for Large Language Model Serving with PagedAttention*, SOSP 2023. [ACM](https://doi.org/10.1145/3600006.3613165), [arXiv](https://arxiv.org/abs/2309.06180), [code](https://github.com/vllm-project/vllm). The paper treats the KV cache like virtual memory: logical token blocks can occupy non-contiguous physical GPU blocks.

**Student example:** a 1,000-page book need not occupy one continuous shelf; a catalog can locate each 16-page bundle on any free shelf.

### Learning objectives

- Explain KV-cache fragmentation and reservation waste.
- Trace logical-to-physical block translation.
- Explain copy-on-write sharing.
- Interpret throughput at matched latency.
- Choose and test a block size.

# Context

## 2) Prerequisites and key concepts

Autoregressive decoding produces one token at a time. The [[KV Cache]] saves prior keys and values so they are not recomputed. Iteration-level scheduling can batch active sequences, but batch size is limited by KV memory.

**Student example:** each student writes an essay of unknown length. Reserving 100 pages for everyone wastes paper; handing out 16-page booklets on demand wastes only the unused tail of the last booklet.

## 3) Historical and technical context

[[P009 - Orca]] improved iteration-level scheduling, but its oracle memory manager assumed ideal knowledge. Existing systems commonly reserved contiguous chunks sized for possible maximum outputs. The PagedAttention paper connects OS virtual-memory ideas to GPU KV caches.

**Student example:** the scheduler is a teacher choosing who works this minute; PagedAttention is the librarian deciding where each student's notes physically live.

# Problem

## 4) Problem addressed

Memory waste comes from over-reservation, external fragmentation between allocations, internal fragmentation inside the final allocation, and duplicate KV data across related decoding sequences.

**Student example:** four students each reserve a full desk although they currently need only one corner; no fifth student can enter despite much unused surface.

# Challenges identified

## 5) Challenges identified

Output lengths are unknown, requests arrive and finish dynamically, attention must read non-contiguous blocks efficiently, and beam/parallel sampling creates shared prefixes that later diverge.

**Student example:** several choose-your-own-adventure readers share chapters 1–5, then branch. Copying chapters 1–5 for every reader is unnecessary.

# Research gap

## 6) Related literature and remaining gap

Continuous batching improved compute utilization; virtual memory solved analogous CPU allocation problems; specialized serving engines optimized execution. The missing piece was block-granular KV allocation integrated with an attention kernel, scheduler, distributed workers, and sharing mechanisms.

**Student example:** having a page table concept is insufficient unless the reader can follow the table while reading and the librarian can allocate pages concurrently.

# Proposed solution

## 7) Proposed solution

vLLM divides each request's KV cache into fixed-size logical blocks, maps them to physical GPU blocks through a block table, allocates them on demand, and uses copy-on-write for shared prefixes. PagedAttention fetches the mapped blocks during attention.

**Student example:** logical blocks `[0,1,2]` may map to physical blocks `[7,2,11]`; the story remains logically ordered because the table supplies the physical address.

# Architecture

## 8) Architecture and system design

The centralized scheduler coordinates GPU workers. A KV-cache manager maintains block tables and CPU/GPU block allocators. Each worker contains a model shard and cache engine.

**Student example:** the scheduler assigns lessons, the cache manager maintains the catalog, and workers retrieve the correct notebook fragments before computation.

# Figures and Diagrams

![[99 Assets/Diagrams/P012/P012-fig01-original-system-and-pagedattention.png]]

**Caption:** Authors' Figures 4 and 5: vLLM overview and PagedAttention reading non-contiguous KV blocks. [Official paper, page 5](https://arxiv.org/pdf/2309.06180#page=5). **Provenance:** cropped original, visually verified 2026-08-17.

# Core equations

## 9) Algorithms, equations, or mechanisms

For query token `i`, block size `B`, and KV block `j`, the paper computes blockwise attention scores and output:

$$A_{ij}=\frac{\exp(q_i^T K_j/\sqrt d)}{\sum_{t=1}^{\lceil i/B\rceil}\exp(q_i^T K_t/\sqrt d)},\qquad o_i=\sum_j V_jA_{ij}^T.$$

**Worked example:** with block size 4, a 10-token sequence needs three blocks. Only the last block wastes two token slots: at most `B-1=3` slots for that request, rather than reserving its maximum possible length.

**Control:** smaller `B` lowers tail waste but increases block-table entries and kernel overhead; larger `B` reverses that tradeoff. The paper uses block size 16 in its main experiments.

# Experimental setup

## 10) Implementation and experimental setup

The paper evaluates OPT-13B, OPT-66B, and OPT-175B using NVIDIA A100/A10G configurations, synthetic and ShareGPT/Alpaca-derived length distributions, single-sequence, parallel sampling, beam search, chatbot, and translation workloads.

**Student example:** testing only fixed 128-token prompts would be like evaluating a cafeteria using students who all arrive and leave simultaneously; real traces vary.

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

| Item | Role |
| --- | --- |
| ShareGPT / Alpaca distributions | realistic request lengths |
| FasterTransformer | static-batching baseline |
| Orca | iteration-level scheduling baseline |
| Throughput at latency target | primary serving metric |

**Student example:** compare cafeterias at the same maximum waiting time; serving more meals by letting queues become arbitrarily slow is not a fair win.

# Results

## 12) Results and what they actually demonstrate

The authors report `2-4x` higher throughput than FasterTransformer and Orca at comparable latency, with larger gains for longer sequences, larger models, and complex decoding. The paper reports vLLM up to `3.58x` Orca's throughput on its chatbot workload. Sharing reduces memory substantially for parallel sampling and beam search.

**Student example:** freeing eight wasted desks permits a larger active class; it does not make any individual student think four times faster.

# What the results demonstrate

- KV-cache allocation can be a first-order serving bottleneck.
- Block allocation and sharing allow larger effective batches.
- Memory improvements translate to measured serving throughput.

# What the results do not demonstrate

- A universal `4x` speedup for every model, GPU, load, or latency objective.
- Reduced dense-attention arithmetic or smaller model weights.
- That current vLLM versions behave exactly like the 2023 prototype.

# Assumptions

The workload has dynamic decoding; block translation overhead is smaller than recovered utilization; compatible kernels and enough request concurrency are available.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

Block-table lookups and non-contiguous access add overhead. Small blocks increase metadata; large blocks increase internal fragmentation. Swapping and recomputation under extreme pressure hurt latency. Central scheduling and specialized kernels add system complexity.

**Student example:** index cards help locate scattered books, but for a single three-page pamphlet the catalog overhead may outweigh the benefit.

# My understanding

Complete after Mihai answers the assessment.

# Misconceptions corrected

Complete after Mihai answers the assessment.

# Conclusions and practical implications

## 14) Conclusions and practical implications

PagedAttention separates logical sequence order from physical KV placement. The recovered capacity supports larger batches and flexible sharing.

**Student example:** rearranging desks does not speed up handwriting; it lets more students work concurrently without wasting the room.

# Connections

## 15) Connections and research-area evolution

PagedAttention builds on [[P009 - Orca]] scheduling and complements [[FlashAttention-2]]: FlashAttention optimizes attention computation/data movement, while PagedAttention manages persistent serving-state placement.

**Student example:** one optimization makes each kitchen station faster; the other reorganizes pantry storage so more orders can remain active.

# Compact glossary

## 16) Compact glossary

- **Logical block:** a sequence-position block visible to a request.
- **Physical block:** actual GPU-memory storage.
- **Block table:** logical-to-physical mapping.
- **Copy-on-write:** share blocks until a branch modifies them.
- **Fragmentation:** unusable free capacity caused by allocation layout or granularity.

**Student example:** a table-of-contents entry is logical; the shelf address is physical.

# Open questions

- How should block size adapt to model, GPU, and workload?
- When does virtual-address-based attention outperform explicit paged kernels?

# Applied relevance

For cloud-fog-edge serving, keep large-model KV paging in capable cloud/fog accelerators and use short-context or smaller models at the edge. Measure tail latency, energy, swap traffic, and fairness across request lengths.

# Assessment

## 17) Five learning questions

1. Name the four KV-cache memory-waste sources discussed by the paper.
2. Explain logical versus physical KV blocks.
3. Explain why copy-on-write helps beam or parallel sampling.
4. Diagnose when block size 16 could be worse than 8 or 32.
5. Separate the causal chain from memory savings to serving throughput.

## 18) Applied design exercise

Design a cloud/fog LLM service with two GPU types. Choose block sizes, admission and eviction rules, swapping/recomputation policy, latency and throughput metrics, and an ablation separating PagedAttention from iteration-level scheduling.

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | confused | recalls | defines | connects | predicts |
| Mechanism | absent | vague | traces mapping | explains sharing | handles pressure |
| Evidence | none | headline | scoped | causal | critical |
| Analysis | none | caveat | tradeoffs | mitigations | experiment |
| Application | absent | generic | workable | justified | controlled |

> Answer Questions 1-5 and the applied exercise before requesting feedback. Answers remain hidden until you respond.

# Review schedule

- 2026-08-18
- 2026-08-24
- 2026-09-16
