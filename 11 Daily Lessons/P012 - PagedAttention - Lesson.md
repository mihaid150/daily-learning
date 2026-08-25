---
type: daily-lesson
paper: "[[P012 - PagedAttention]]"
date: 2026-08-17
slot: 2
assessment_status: pending
---

# Daily lesson — PagedAttention

## 1) Paper identification and why it matters

Kwon et al., *Efficient Memory Management for Large Language Model Serving with PagedAttention*, SOSP 2023. [Paper](https://arxiv.org/abs/2309.06180). It applies virtual-memory-style paging to the LLM KV cache. **Student example:** a book's consecutive pages may live on different shelves if a catalog preserves their order.

Learning goals: explain KV-cache waste, trace block mapping and copy-on-write, interpret throughput at matched latency, and choose a block size.

## 2) Prerequisites and key concepts

Autoregressive decoding appends one token at a time; the KV cache preserves prior keys/values. **Example:** issue fixed-size 16-page booklets on demand instead of reserving a 100-page notebook for every student.

## 3) Historical and technical context

Orca improved iteration-level scheduling but assumed ideal memory management. **Example:** the scheduler chooses who works; the cache manager decides where their notes live.

## 4) Problem addressed

Reservation, external fragmentation, internal fragmentation, and duplication reduce usable KV capacity. **Example:** half-empty reserved desks prevent another student from entering.

## 5) Challenges identified

Outputs have unknown length, requests arrive dynamically, blocks are non-contiguous, and branches share then diverge. **Example:** readers share chapters 1–5 before choosing different endings.

## 6) Related literature and remaining gap

Paging and continuous batching existed separately; an integrated attention kernel, allocator, scheduler, and sharing mechanism was missing. **Example:** a catalog helps only if readers and librarians actually use it during retrieval.

## 7) Proposed solution

Map fixed-size logical KV blocks to on-demand physical GPU blocks; use copy-on-write for shared prefixes. **Example:** logical `[0,1,2]` can map to physical `[7,2,11]` without changing token order.

## 8) Architecture and system design

![[99 Assets/Diagrams/P012/P012-fig01-original-system-and-pagedattention.png]]

Authors' Figures 4–5, cropped from the [official paper, page 5](https://arxiv.org/pdf/2309.06180#page=5), visually verified 2026-08-17. A scheduler, KV manager, allocators, and GPU workers cooperate. **Example:** teacher, catalog, shelf manager, and readers have separate roles.

## 9) Algorithms and mechanisms

For block size `B`, PagedAttention reads each mapped `K_j,V_j` block:

$$A_{ij}=\frac{e^{q_i^TK_j/\sqrt d}}{\sum_t e^{q_i^TK_t/\sqrt d}},\qquad o_i=\sum_jV_jA_{ij}^T.$$

With `B=4`, ten tokens need three blocks; only two slots are unused. Smaller blocks reduce tail waste but add metadata/lookup overhead; larger blocks reverse the tradeoff. Main experiments use `B=16`.

## 10) Implementation and experimental setup

The paper evaluates OPT-13B/66B/175B on A100/A10G systems with synthetic and ShareGPT/Alpaca-derived lengths, including ordinary, parallel, beam, chatbot, and translation workloads. **Example:** variable arrivals are a fairer cafeteria test than synchronized customers.

## 11) Baselines and metrics

Baselines include FasterTransformer and Orca; the key metric is throughput at comparable latency. **Example:** serving more meals is not a win if waiting time becomes unlimited.

## 12) Results and interpretation

The authors report `2–4×` throughput over the compared systems at similar latency and up to `3.58×` Orca on the chatbot workload. Gains grow with larger models, longer sequences, and complex decoding. **Example:** recovering desks allows a larger class; it does not make one student think four times faster.

Supported: KV allocation is a major serving bottleneck. Not supported: universal `4×` speed or less model computation.

## 13) Limitations and edge cases

Paging adds lookup/kernel complexity; tiny blocks enlarge tables; large blocks waste tails; swapping/recomputation harms latency. **Example:** a library catalog is excessive for one pamphlet.

## 14) Conclusions and practical implications

Logical sequence order need not equal physical KV contiguity. **Example:** rearranging desks increases room capacity, not handwriting speed.

## 15) Connections and evolution

PagedAttention complements Orca scheduling and FlashAttention computation. **Example:** one reorganizes the pantry; the other accelerates the cooking station.

## 16) Glossary

- Logical block: sequence-visible token block.
- Physical block: actual GPU allocation.
- Block table: mapping between them.
- Copy-on-write: share until modification.
- Fragmentation: free capacity unusable due to layout/granularity.

**Example:** table-of-contents order is logical; shelf address is physical.

## 17) Five learning questions

1. Name the four KV-cache waste sources.
2. Explain logical versus physical KV blocks.
3. Why does copy-on-write help parallel decoding?
4. When might block size 16 lose to 8 or 32?
5. Trace the causal chain from memory savings to throughput.

## 18) Applied exercise

Design a cloud/fog LLM service with two GPU types. Choose block sizes, admission/eviction, swapping or recomputation, metrics, and an ablation separating paging from iteration-level scheduling.

## 19) Self-assessment rubric

Score concepts, mechanism, evidence, critical analysis, and applied reasoning from 0 (absent) to 4 (research-ready), maximum 20.

> Answer the five questions and exercise in your own words. I will evaluate them and update the vault; answers remain hidden until then.

