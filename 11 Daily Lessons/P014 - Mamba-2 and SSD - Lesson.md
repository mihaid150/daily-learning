---
type: daily-lesson
paper: "[[P014 - Transformers are SSMs]]"
date: 2026-08-18
slot: 2
status: assessment-pending
---

# Daily ML Paper Learning - Mamba-2 and SSD

## 1) Paper identification and why it matters

*Transformers are SSMs: Generalized Models and Efficient Algorithms Through Structured State Space Duality*, Tri Dao and Albert Gu, ICML 2024. Sources: [arXiv](https://arxiv.org/abs/2405.21060), [official PDF](https://openreview.net/pdf?id=ztn8FCR1td), [code](https://github.com/state-spaces/mamba).

The paper unifies structured state-space models and attention-like computation through semiseparable matrices. It yields SSD and Mamba-2, and directly tests the fixed-state retrieval bottleneck raised in the P005 assessment.

Learning objectives: explain SSD's recurrent and matrix forms; trace finite-state storage; explain chunkwise tensor-core execution; interpret recall and speed evidence; design a retrieval-sensitive deployment test.

## 2) Prerequisites and key concepts

An SSM updates `h_t = A_t h_{t-1} + B_t x_t` and reads `y_t = C_t^T h_t`. A semiseparable matrix compactly represents all causal input-output influences. Kernel attention uses a finite feature map instead of softmax. Tensor cores accelerate dense matrix multiplication.

## 3) Historical and technical context

Transformers offer direct content-addressable retrieval but quadratic training cost and a growing KV cache. S4 and Mamba offer linear scaling and fixed inference state. Mamba's selective scan was practical, but less able than dense attention kernels to exploit GPU matmul units.

## 4) Problem addressed

The paper seeks a common theory for structured SSMs and attention variants, a GPU-efficient algorithm for selective recurrence, and an architecture that scales while retaining useful long-context capacity.

## 5) Challenges identified

General SSMs are not ordinary attention; sequential recurrence underuses parallel hardware; finite state must compress growing independent information; and comparisons require matched data, tokenizer, size, and budget.

## 6) Related literature and what gap remained

Linear attention connected kernel attention with RNNs; S4 connected recurrence with convolution; Mamba added selectivity; FlashAttention-2 optimized exact softmax attention. Missing was a broader structured-matrix framework, a blockwise algorithm combining recurrence and matmul, and a scalable architecture derived from it.

## 7) Proposed solution

The authors identify SSM transformations with semiseparable matrices, define structured masked attention, isolate their SSD intersection, and compute SSD by using an attention-like matrix form inside chunks while passing recurrent summaries between chunks. Mamba-2 builds a parallel block around this SSD layer.

## 8) Architecture and system design

Mamba-2 produces `A`, `B`, `C`, and `X` branches in parallel, applies a short convolution and activation, runs SSD, normalizes and gates the result, then projects to model width. This removes Mamba-1's sequential input projections and supports cleaner tensor parallelism.

![[99 Assets/Diagrams/P014/P014-fig01-original-architecture.png]]

**Figure 6:** Mamba-1's sequential block versus Mamba-2's parallel block. Cropped original from [PDF page 23](https://arxiv.org/pdf/2405.21060#page=23), visually verified against the authors' caption.

## 9) Algorithms, equations, or mechanisms

For a scalar transition per head:

`h_t = a_t h_{t-1} + B_t x_t`, and `y_t = C_t^T h_t`.

Expanding the recurrence gives:

`y_t = sum_(s<=t) C_t^T [prod_(j=s+1)^t a_j] B_s x_s`.

The product is an input-dependent decay mask; `C_t^T B_s` is attention-like, but SSD has no softmax and does not reproduce arbitrary softmax attention.

Worked example: a scalar state stores Fact A as `+1`; decay `.5` leaves `.5`; Fact B adds `+2`, yielding `2.5`; another `.5` leaves `1.25`. That scalar cannot uniquely recover both facts. More state dimensions provide more storage directions; attention can instead revisit separate token values.

SSD chunks a sequence. Diagonal blocks use GPU-friendly matmul, while recurrent states carry off-diagonal influence. State size `N` trades capacity for resources; chunk size trades local work for utilization; adding attention improves direct retrieval but reintroduces quadratic work.

## 10) Implementation and experimental setup

Models range from roughly 125M to 2.7B parameters, trained on the Pile. Scaling experiments use Chinchilla-like budgets; full downstream models use 300B tokens. Kernel timing is on an NVIDIA A100 80GB PCIe. MQAR varies multiple key-value associations to stress retrieval.

## 11) Datasets, baselines, and evaluation metrics

| Item | Role | Detail |
| --- | --- | --- |
| Pile | language modeling | perplexity and pretraining source |
| MQAR | retrieval stress | independent key-value associations |
| Mamba / Transformer++ / Pythia / attention / Based | baselines | architecture, quality, and recall |
| Perplexity / zero-shot accuracy / kernel time | metrics | modeling and systems evidence kept separate |

## 12) Results and what they actually demonstrate

The SSD kernel is reported 2-8x faster than Mamba's fused scan at state size 64 and faster than FlashAttention-2 from length 2K on the tested A100 setup. Mamba-2-2.7B reports Pile perplexity 6.09 and average zero-shot accuracy 60.2, versus Mamba-2.8B at 6.22 and 59.9.

In a matched 2.7B study, adding six attention layers improves Mamba-2 from 6.09 to 5.95 Pile perplexity and from 60.2 to 61.0 average zero-shot accuracy. On MQAR, larger state sizes consistently improve recall. The authors state they cannot isolate which Mamba-2 change explains all its improvement over Mamba-1 at controlled state size.

Supported: SSD can exploit matmul hardware; recurrent state capacity matters; limited attention complements compressed memory. Unsupported: universal speed superiority, equivalence to arbitrary softmax attention, or elimination of worst-case retrieval limits.

## 13) Limitations, failure modes, assumptions, and edge cases

Finite state can overwrite or entangle independent facts. Short sequences may favor Transformer blocks with efficient MLPs. SSD's scalar-identity transition is more restrictive than general selective SSMs. Tests stop at 2.7B and one main accelerator family. Aggregate benchmarks can hide exact-retrieval failures.

## 14) Conclusions and practical implications

The key lesson is dual: choose a computational form suited to the execution phase, and treat recurrent state as a bounded memory budget. Benchmark retrieval load - the number and similarity of facts that must remain independently accessible - rather than sequence length alone.

## 15) Connections to previous papers and how the area is evolving

Mamba-2 extends [[P005 - Mamba]], adopts the hardware-aware stance of [[P004 - FlashAttention]] and [[P011 - FlashAttention-2]], and sharpens the comparison with [[P001 - Attention Is All You Need]]. Its hybrid evidence motivates architectures combining recurrent compression with occasional direct retrieval.

## 16) Compact glossary

- **Semiseparable matrix:** causal matrix whose off-diagonal blocks have compact factors.
- **SSD:** a transformation with recurrent SSM and structured attention-like forms.
- **State expansion `N`:** memory capacity allocated per head.
- **Chunk:** local block computed with matmul.
- **MQAR:** controlled multi-fact associative-recall task.

## 17) Five learning questions of increasing difficulty

1. What two computational forms does SSD give one transformation?
2. Why can chunkwise matmul beat a fused scan while keeping linear global scaling?
3. How do larger state and attention differ as retrieval mechanisms?
4. Why does a 2-8x kernel result not imply universal whole-model speedup?
5. When would you choose pure Mamba-2, a hybrid, or a Transformer?

## 18) Applied design or reasoning exercise

Design an incident monitor for 100 edge sensors where queries may request one of 50 independent events from the last hour. Specify state size, chunking, any attention or external memory, device/cloud split, latency and recall metrics, and an ablation varying fact count while holding sequence length fixed.

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | absent | named | mostly correct | precise | transferable |
| Mechanism | absent | vague | one form | linked forms | tradeoffs diagnosed |
| Evidence | absent | claim | one result | scoped | synthesized |
| Critical analysis | absent | generic | one limit | assumptions | failure tests |
| Applied reasoning | absent | sketch | plausible | metrics | justified design |

> Answer the five questions and the applied exercise in your own words. I will evaluate the response, correct misconceptions, explain weak points, and update the vault afterward.
