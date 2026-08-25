---
type: daily-lesson
paper: "[[P013 - Online Softmax]]"
date: 2026-08-18
slot: 1
assessment_status: pending
---

# Daily lesson — Online Softmax

## 1) Paper identification and why it matters

Milakov and Gimelshein, *Online Normalizer Calculation for Softmax* (2018). [Paper](https://arxiv.org/abs/1805.02867), [code](https://github.com/NVIDIA/online-softmax). It is today's targeted remediation because your completed FlashAttention evaluation showed that exact block-summary rescaling remained unclear.

Objectives: derive the running update, merge blocks, connect the rule to FlashAttention, and scope the benchmarks.

## 2) Prerequisites and key concepts

Softmax is `y_i=e^{x_i}/sum_j e^{x_j}`. Direct exponentials overflow; safe softmax subtracts the global maximum but normally requires separate maximum and summation passes.

## 3) Historical and technical context

Softmax has low arithmetic intensity, so vector-memory traffic may dominate. Online statistical algorithms suggested maintaining a correctable summary rather than rereading data.

## 4) Problem addressed

Compute classical, stable—not approximate—softmax with fewer memory accesses.

## 5) Challenges identified

The stable denominator depends on a global maximum that is unknown until the vector ends. A later larger value changes the reference point for every earlier exponential.

## 6) Related literature and remaining gap

Naive softmax was unsafe; safe softmax was stable but needed four accesses per element in the paper's accounting. The missing method was an exact one-pass normalizer with a parallel merge operation.

## 7) Proposed solution

Maintain maximum `m_j` and shifted sum `d_j`:

$$m_j=\max(m_{j-1},x_j),\qquad d_j=d_{j-1}e^{m_{j-1}-m_j}+e^{x_j-m_j}.$$

The first term rebases all earlier mass when the maximum changes. A second pass emits the final probabilities.

## 8) Architecture and system design

![[99 Assets/Diagrams/P013/P013-fig01-original-algorithm3.png]]

Authors' Algorithm 3, cropped from the [official PDF, page 3](https://arxiv.org/pdf/1805.02867#page=3), visually verified 2026-08-18. Sequential execution retains `(m,d)`; parallel execution reduces independently computed summaries using an associative operator.

## 9) Algorithms, equations, and worked example

Merge summaries `(m_a,d_a)` and `(m_b,d_b)` using

$$m=\max(m_a,m_b),\qquad d=d_ae^{m_a-m}+d_be^{m_b-m}.$$

For A=`[2,1]`, `m_a=2`, `d_a=1+e^-1=1.3679`. For B=`[3,0]`, `m_b=3`, `d_b=1+e^-3=1.0498`.

$$d=e^{-1}(1.3679)+1(1.0498)=1.5530,$$

exactly matching `e^-1+e^-2+1+e^-3` under global maximum 3. The `e^-1` factor is the old-block correction that was missing in your earlier explanation.

## 10) Implementation and experimental setup

CUDA C with CUB 1.8.0 on one Tesla V100 PCIe 16GB, FP32, batch sizes 4,000 and 10, varying vector length and TopK.

## 11) Baselines and metrics

The paper compares safe softmax, online softmax, and separate versus fused Softmax+TopK using runtime and speedup on synthetic vectors.

## 12) Results and interpretation

Online softmax reaches up to `1.3x`; lengths at least 1,000 show roughly `1.15x`, and large-batch lengths at least 4,000 approach `1.3x`. Fused Online Softmax+TopK reaches `1.5-5x`, with the largest result near length 25,000 and small `K`.

Supported: fewer accesses accelerate bandwidth-bound shapes. Unsupported: online normalization alone causes the complete `5x`, or the speedups transfer universally.

## 13) Limitations and edge cases

Small batches underutilize GPUs; scalar exponentials can matter when bandwidth is not limiting; the study uses one older GPU and synthetic vectors; reduction order changes rounding.

## 14) Conclusions and practical implications

When a running maximum increases, old exponential mass must be rebased. This invariant makes blockwise exact softmax possible.

## 15) Connections and evolution

FlashAttention extends `(m,d)` with a partial weighted output and applies the merge to score tiles. FlashAttention-2 preserves the logic while improving scheduling and non-matmul overhead.

## 16) Compact glossary

- Normalizer: softmax denominator.
- Rebasing: expressing old mass relative to a new maximum.
- Associative reduction: summaries may be grouped in any tree.
- Arithmetic intensity: FLOPs per byte transferred.

## 17) Five learning questions

1. Why is naive softmax unsafe?
2. What does `d_j` represent?
3. Why multiply old `d` by `e^(m_old-m_new)`?
4. Merge summaries for `[4,2]` and `[5,1]`.
5. Why are `1.3x` softmax and `5x` fused Softmax+TopK compatible results?

## 18) Applied design exercise

Compare safe and online softmax on A100, a fog GPU, and CPU while holding shapes fixed. Measure bytes, runtime, bandwidth, numerical error, occupancy, and energy; vary batch size and vector length.

## 19) Self-assessment rubric

Score concepts, mechanism, evidence, critical analysis, and application from 0 to 4. A mechanism score of 4 requires deriving the merge and explaining its invariant.

> Answer the five questions and exercise before requesting feedback. I will evaluate the response and update the vault afterward.

