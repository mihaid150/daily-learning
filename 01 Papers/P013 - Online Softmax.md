---
id: P013
type: paper
kg_schema: 1
title: "Online Normalizer Calculation for Softmax"
short_title: Online Softmax
authors: [Maxim Milakov, Natalia Gimelshein]
year: 2018
venue: arXiv
status: lesson-created
date_studied: 2026-08-18
difficulty: intermediate
score:
paper_type: targeted-remediation-foundational-systems
topics: [softmax, numerical-stability, gpu, memory-access, parallel-reduction]
zotero_key:
doi: "10.48550/arXiv.1805.02867"
arxiv_id: "1805.02867"
previous_paper: "[[P012 - PagedAttention]]"
next_paper: "[[P014 - Transformers are SSMs]]"
requires:
  - "[[Self-Attention]]"
  - "[[IO Complexity]]"
introduces:
  - "[[Online Softmax]]"
addresses:
  - "[[IO Complexity]]"
related_to:
  - "[[P004 - FlashAttention]]"
  - "[[P011 - FlashAttention-2]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P013/P013-fig01-original-algorithm3.png"
review_1: 2026-08-19
review_2: 2026-08-25
review_3: 2026-09-17
---

# Central idea

## 1) Paper identification and why it matters

Milakov and Gimelshein, *Online Normalizer Calculation for Softmax* (2018). [arXiv](https://arxiv.org/abs/1805.02867), [official code](https://github.com/NVIDIA/online-softmax). The paper computes the stable softmax maximum and normalizer together in one pass, reducing memory accesses and enabling parallel summary merging.

This is targeted remediation for [[P004 - FlashAttention]]: Mihai answered its evaluation, but the recorded gap was the exact rescaling of old statistics when a new block maximum appears.

### Learning objectives

- distinguish naive, safe, and online softmax;
- derive the running rescaling update;
- merge two independently computed block summaries;
- connect associativity to parallel reductions and FlashAttention;
- scope the V100 benchmark claims correctly.

# Context

## 2) Prerequisites and key concepts

For vector `x`, softmax is `y_i=e^{x_i}/sum_j e^{x_j}`. Direct exponentiation may overflow. Safe softmax subtracts `m=max(x)`, but conventional safe evaluation requires a maximum pass, a sum pass, and an output pass.

## 3) Historical and technical context

Softmax is low in arithmetic intensity, so memory traffic can dominate. Prior implementations stabilized it by finding the maximum first. The authors draw inspiration from online variance algorithms: retain a small summary that can be corrected as new observations arrive.

# Problem

## 4) Problem addressed

Compute classical, numerically safe softmax with fewer vector-memory accesses, without approximating its probabilities.

# Challenges identified

## 5) Challenges identified

The normalizer depends on the global maximum, but that maximum is unknown until all elements are seen. If a later value increases the maximum, every earlier exponential has effectively been expressed in the wrong coordinate system.

# Research gap

## 6) Related literature and remaining gap

Naive softmax is unsafe; safe softmax is stable but uses four accesses per element in the authors' accounting. Faster alternatives often changed the function. The gap was exact safe softmax with a one-pass normalizer and parallel reduction rule.

# Proposed solution

## 7) Proposed solution

Maintain running maximum `m_j` and shifted exponential sum `d_j`:

$$m_j=\max(m_{j-1},x_j),$$

$$d_j=d_{j-1}e^{m_{j-1}-m_j}+e^{x_j-m_j}.$$

The first term rescales all prior mass to the new maximum. A second pass emits `y_i=e^{x_i-m_V}/d_V`.

# Architecture

## 8) Architecture and system design

The sequential scan maintains only `(m,d)`. The parallel form summarizes partitions independently and combines summaries with an associative and commutative operator, allowing tree reduction on GPUs.

# Figures and Diagrams

![[99 Assets/Diagrams/P013/P013-fig01-original-algorithm3.png]]

**Caption:** Algorithm 3, “Safe softmax with online normalizer calculation.” [Official PDF, page 3](https://arxiv.org/pdf/1805.02867#page=3). **Provenance:** cropped original, visually verified 2026-08-18.

# Core equations

## 9) Algorithms, equations, or mechanisms

Two summaries `(m_a,d_a)` and `(m_b,d_b)` merge using

$$m=\max(m_a,m_b),\qquad d=d_ae^{m_a-m}+d_be^{m_b-m}.$$

**Worked example:** block A scores `[2,1]` give `m_a=2`, `d_a=1+e^{-1}=1.3679`. Block B `[3,0]` gives `m_b=3`, `d_b=1+e^{-3}=1.0498`. The merged maximum is 3 and

$$d=e^{2-3}(1.3679)+e^{3-3}(1.0498)=1.5530,$$

equal to `e^{-1}+e^{-2}+1+e^{-3}` computed directly under global maximum 3. The factor `e^{-1}` is the essential rescaling of the old block.

Bounds: the running maximum cannot overflow, and the paper proves `1 <= d_j <= j`.

# Experimental setup

## 10) Implementation and experimental setup

CUDA C benchmarks use CUB 1.8.0 on an NVIDIA Tesla V100 PCIe 16GB, FP32, with batch sizes 4,000 and 10 vectors, varying vector length and TopK size.

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

| Item | Role |
| --- | --- |
| Synthetic FP32 vectors | controlled GPU workload |
| Safe softmax | exact stable baseline |
| Online softmax | fewer memory accesses |
| Separate/fused Softmax+TopK | fusion comparison |
| Execution time/speedup | performance metric |

# Results

## 12) Results and what they actually demonstrate

The paper reports up to `1.3x` online-softmax speedup. For vectors of length at least 1,000 it reports roughly `1.15x`; large batches and lengths at least 4,000 approach `1.3x`. Fused Online Softmax+TopK reports `1.5-5x`, with the maximum near vector length 25,000 and small `K`.

# What the results demonstrate

- Reducing accesses from four to three per element can accelerate bandwidth-sensitive softmax.
- Fusing softmax and TopK can avoid still more memory traffic.
- The merge rule enables parallel exact normalization.

# What the results do not demonstrate

- Universal speedups on modern GPUs or every vector shape.
- That online softmax alone explains the full `5x`; fusion contributes heavily.
- End-to-end Transformer or FlashAttention performance.

# Assumptions

The workload is sufficiently memory-bandwidth limited, the reduction maps efficiently to hardware, and finite-precision errors remain acceptable.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

Small batches may underutilize the GPU. Extra exponentials/scalar work can matter when bandwidth is not limiting. The empirical study uses one GPU generation and synthetic vectors. Parallel reduction order can change rounding.

# My understanding

Complete after Mihai answers the assessment.

# Misconceptions corrected

Pending: verify that Mihai can now derive the old-summary rescaling rather than merely state “track max and denominator.”

# Conclusions and practical implications

## 14) Conclusions and practical implications

Whenever the maximum changes, previously accumulated exponentials must be rebased. This small algebraic invariant is what allows exact blockwise normalization and later tiled attention algorithms.

# Connections

## 15) Connections and research-area evolution

[[P004 - FlashAttention]] extends the `(m,d)` summary with a partial weighted output and applies it to score tiles. [[P011 - FlashAttention-2]] reduces non-matmul overhead while preserving the same normalization logic. The paper exemplifies trading a few FLOPs for fewer memory accesses.

# Compact glossary

## 16) Compact glossary

- **Normalizer:** denominator of softmax.
- **Running maximum:** maximum observed so far.
- **Rebasing:** rescaling old exponential mass to a new maximum.
- **Associative reduction:** summaries may be grouped in any tree structure.
- **Arithmetic intensity:** computation performed per byte transferred.

# Open questions

- How do reduction order and lower precision affect error?
- When do extra scalar exponentials outweigh memory-access savings?

# Applied relevance

For heterogeneous cloud/fog inference, dispatch between validated kernels by hardware and shape. Do not infer that an unsupported edge accelerator benefits merely because the algorithm reduces accesses.

# Assessment

## 17) Five learning questions

1. Why is naive softmax unsafe, and why does safe softmax use extra passes?
2. What does `d_j` represent after processing element `j`?
3. Why must old `d` be multiplied by `e^(m_old-m_new)`?
4. Merge summaries for `[4,2]` and `[5,1]` without concatenating the blocks.
5. Explain why `1.3x` softmax and `5x` fused Softmax+TopK are not contradictory.

## 18) Applied design exercise

Design a kernel-selection experiment across A100, a fog GPU, and CPU: compare safe versus online softmax while holding vector shapes fixed; record bytes, runtime, bandwidth, numerical error, occupancy, and energy; then test batch-size and vector-length interactions.

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | confused | recalls | defines | relates | predicts |
| Mechanism | absent | tracks max | states update | derives merge | proves invariant |
| Evidence | none | headline | scopes setup | separates fusion | critiques transfer |
| Analysis | none | caveat | bottleneck | tradeoffs | experiment |
| Application | absent | generic | workable | controlled | portable |

> Answer Questions 1-5 and the applied exercise before requesting feedback. Do not look up an answer key; feedback follows your response.

# Review schedule

- 2026-08-19
- 2026-08-25
- 2026-09-17
