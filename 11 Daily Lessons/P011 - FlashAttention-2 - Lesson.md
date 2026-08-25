---
type: daily-lesson
paper: "[[P011 - FlashAttention-2]]"
date: 2026-08-17
slot: 1
assessment_status: pending
---

# Daily ML Paper Learning — FlashAttention-2

## 1) Paper identification and why it matters

**Tri Dao, “FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning,” ICLR 2024.** [arXiv](https://arxiv.org/abs/2307.08691) · [official PDF](https://tridao.me/publications/flash2/flash2.pdf) · [OpenReview](https://openreview.net/forum?id=mZn2Xyh9Ec) · [code](https://github.com/Dao-AILab/flash-attention)

**Your short FlashAttention recap:** standard attention forms an `N x N` score matrix, applies softmax, and multiplies by `V`. The original FlashAttention computes the same dense result tile-by-tile in fast on-chip memory. Online softmax merges the tiles exactly, and backward recomputes tiles instead of saving them. This avoids quadratic HBM intermediates and reduces extra memory to linear in sequence length, but the arithmetic is still quadratic.

FlashAttention-2 keeps that algorithmic idea and asks a lower-level question: are GPU thread blocks and warps receiving the work efficiently? The answer was “not yet.”

After this lesson, you should be able to explain the original FlashAttention insight, the three FlashAttention-2 changes, the split-Q warp layout, the benchmark scope, and a safe deployment test.

## 2) Prerequisites and key concepts

- `O = softmax(QK^T)V` is computed independently per attention head.
- A **thread block** is a cooperating group scheduled on one GPU streaming multiprocessor.
- A **warp** is 32 threads executing together; the studied kernel usually uses 4 or 8 warps per block.
- **Occupancy** describes whether enough work is available to keep GPU resources busy.
- **Shared memory** is fast, on-chip storage shared by warps; communication through it still costs loads, stores, and synchronization.
- **Registers** are faster but scarce. Too much live state causes spilling and slowdown.
- A100 Tensor Cores make low-precision matmul far faster than scalar FP32 work: the paper cites 312 versus 19.5 TFLOPs/s theoretical peak.

## 3) Historical and technical context

FlashAttention (2022) showed that exact dense attention was often limited by HBM traffic rather than FLOPs alone. It fused the kernel, tiled data into SRAM, used online softmax, and recomputed in backward. Yet it reached only about 25-40% of theoretical A100 throughput, far below optimized GEMM. FlashAttention-2 targets the bottlenecks left behind after the major HBM problem was solved.

## 4) Problem addressed

Formally, compute the same exact attention output with `O(N^2 d)` work and `O(N)` extra memory, but achieve substantially higher realized GPU throughput.

Practically, long sequences often force small batches. If scheduling only spans batch and heads, there may be too few thread blocks to occupy all SMs. Inside a block, the original warp layout also writes partial outputs to shared memory and reduces them.

## 5) Challenges identified

1. Online softmax contains expensive non-matmul operations.
2. Long-sequence/small-batch shapes may expose too little block-level parallelism.
3. Cross-warp reductions add shared-memory traffic and barriers.
4. Larger tiles trade fewer memory operations for higher register/SRAM pressure.
5. Attention-kernel speed is only one contributor to end-to-end training speed.

## 6) Related literature and what gap remained

The original [[P004 - FlashAttention]] supplied exact I/O-aware attention. Online-softmax research supplied incremental normalization, and Triton work suggested reversing loop order and parallelizing along sequence length. The gap was an integrated algorithm and implementation that combined lower scalar overhead, more block-level parallelism, better warp ownership, and end-to-end evidence.

## 7) Proposed solution

FlashAttention-2 changes three things:

1. It keeps an unnormalized output accumulator, normalizes once at the end, and stores only row log-sum-exp for backward.
2. It parallelizes along sequence length: forward blocks own query-row tiles; backward blocks own key/value column tiles and atomically accumulate `dQ`.
3. It changes warp work partitioning from split-`K,V` to split-`Q`, eliminating the forward output reduction between warps.

The authors claim roughly `2x` throughput over FlashAttention. My interpretation: the paper improves how the same exact operation is mapped to hardware; it does not invent a different attention function.

## 8) Architecture and system design

![[99 Assets/Diagrams/P011/P011-fig01-original-work-partitioning.png]]

**Figure 3: work partitioning between warps in the forward pass.** [Official PDF, page 9](https://tridao.me/publications/flash2/flash2.pdf#page=9). Provenance: cropped original, rendered from the official PDF and visually verified on 2026-08-17.

On the left, FlashAttention splits `K^T` and `V` among warps. Each warp produces a partial contribution, so the block must communicate and combine partial outputs. On the right, FlashAttention-2 splits `Q` rows. Each warp consumes common `K,V` but owns its output rows, so no cross-warp output reduction is needed.

This is not a multi-GPU scheduler, serving policy, or sparse-attention design. It operates at the GPU-kernel layer.

## 9) Algorithms, equations, or mechanisms

For successive score tiles `S^(j)=Q_i K_j^T`, keep a running maximum `m`, sum `ell`, and unnormalized output `O_tilde`:

$$m^{(j)}=\max(m^{(j-1)},\operatorname{rowmax}(S^{(j)})),$$

$$\ell^{(j)}=e^{m^{(j-1)}-m^{(j)}}\ell^{(j-1)}+\operatorname{rowsum}(e^{S^{(j)}-m^{(j)}}),$$

$$\widetilde O^{(j)}=e^{m^{(j-1)}-m^{(j)}}\widetilde O^{(j-1)}+e^{S^{(j)}-m^{(j)}}V_j.$$

Normalize once: `O = O_tilde / ell`. Store `L = m + log(ell)` for backward. Rescaling old terms whenever the maximum changes makes the result equivalent to one global stable softmax.

**Worked shape example:** with `N=8192`, `d=128`, and `128 x 128` tiles, the full score matrix has 67,108,864 elements, but a working score tile has only 16,384. There are 64 query-row tiles, adding up to 64 independently schedulable forward blocks per batch-head pair.

**Hyperparameter tradeoff:** tile sizes are usually selected from `{64,128} x {64,128}`. Larger tiles may reduce loads/stores, but can spill registers or exceed shared memory; then performance collapses or the kernel cannot run.

## 10) Implementation and experimental setup

Kernel tests use an A100 80GB SXM4, sequence lengths from 512 to 16K, hidden size 2048, head dimensions 64 or 128, causal and non-causal masks, and batch sizes chosen to keep 16K total tokens. Baselines are PyTorch attention, original FlashAttention, xFormers, and Triton FlashAttention.

End-to-end tests train GPT-style 1.3B and 2.7B models at 2K or 8K context on eight A100 80GB GPUs.

## 11) Datasets, baselines, and evaluation metrics

| Evaluation | Comparison | Metric |
| --- | --- | --- |
| Synthetic attention shapes | PyTorch, FlashAttention, xFormers, Triton | forward/backward TFLOPs/s |
| GPT-style 1.3B/2.7B training | no FlashAttention, FlashAttention, FlashAttention-2 | TFLOPs/s/GPU and MFU |

These are performance experiments, not predictive-quality comparisons. The FLOP-count convention affects reported utilization, especially for causal attention.

## 12) Results and what they actually demonstrate

The authors report FlashAttention-2 at `1.7-3.0x` original FlashAttention, `1.3-2.5x` Triton FlashAttention, and `3-10x` standard PyTorch attention across tested kernel settings. Peak attention reaches about 230 TFLOPs/s (73% of A100 theoretical peak).

End-to-end GPT training reaches up to 225 TFLOPs/s/GPU (72% MFU): up to `1.3x` original FlashAttention and `2.8x` a no-FlashAttention baseline. For the 2.7B model at 8K context, the table gives 80, 175, and 225 TFLOPs/s respectively.

**Supported:** better work partitioning substantially improves utilization on the studied A100 shapes and survives end-to-end integration.

**Not supported:** a universal `2x` model-training or inference speedup, better task quality, or identical gains on fog/edge accelerators.

## 13) Limitations, failure modes, assumptions, and edge cases

- Strongest evidence is A100-specific; portability needs re-engineering and testing.
- Block sizes are manually tuned by head dimension.
- Backward uses atomic additions for `dQ`, with synchronization and floating-point-order implications.
- Exact means mathematically equivalent, not necessarily bitwise identical.
- Small or irregular shapes may not amortize the optimized kernel.
- Dense attention still costs `O(N^2 d)` arithmetic.
- H100 results did not yet exploit Hopper-specific instructions in this paper.

## 14) Conclusions and practical implications

Remember two layers:

- FlashAttention: stop materializing the quadratic attention intermediates in HBM.
- FlashAttention-2: schedule the remaining exact work so SMs stay busy and warps communicate less.

For deployment, benchmark the real tensor shapes, validate outputs and gradients, monitor register spills and occupancy, and keep a compatible fallback.

## 15) Connections to previous papers and how the area is evolving

- [[P004 - FlashAttention]]: direct predecessor; I/O algorithm versus refined GPU mapping.
- [[P001 - Attention Is All You Need]]: same dense attention semantics.
- [[P009 - Orca]]: a higher scheduling layer for requests and iterations; its kernels can benefit independently.
- [[P005 - Mamba]]: changes the architecture to linear recurrence; FlashAttention-2 retains dense quadratic attention.
- Later Hopper, FP8, grouped-query, and compiler work continues this line, but those later results are not evidence from this paper.

## 16) Compact glossary

- **Occupancy:** how fully GPU execution resources are supplied with runnable work.
- **Warp:** 32 GPU threads executing together.
- **Split-K:** dividing a reduction dimension, which requires partial-result combination.
- **Register spilling:** overflow of register state into slower memory.
- **MFU:** realized model FLOPs divided by theoretical device throughput.
- **Log-sum-exp:** stable softmax normalization statistic.

## 17) Five learning questions of increasing difficulty

1. What tensor does FlashAttention avoid materializing, and which quadratic cost remains?
2. Why can a long sequence produce low GPU occupancy when the batch is small?
3. Why does splitting `Q` across warps reduce communication compared with splitting `K,V`?
4. How can a larger tile slow the kernel despite reducing shared-memory loads?
5. Why can a `2x` attention-kernel gain become only up to `1.3x` end-to-end, and what would you measure to confirm the bottleneck?

## 18) Applied design or reasoning exercise

Design attention-kernel selection for an A100 cloud trainer, two fog GPU classes, and CPU-only edge nodes. Specify capability checks, exactness and gradient tolerances, tile/fallback choices, kernel/model/energy/end-to-end metrics, and an ablation separating kernel gains from network or serving gains. Add one test for federated participation bias if faster fog nodes contribute more often.

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | confused | recalls terms | defines terms | links hierarchy to runtime | predicts hardware effects |
| Mechanism | cannot trace | says “parallelism” | names changes | traces ownership | explains forward/backward tradeoffs |
| Evidence | no evidence | headline only | kernel vs model clear | scopes setup | critiques FLOP convention |
| Critical analysis | universal claim | one caveat | limitations clear | mitigations | portability experiment |
| Applied reasoning | incomplete | generic | workable | justified | controlled multi-layer ablation |

> Answer the five questions and the applied exercise in your own words. I will evaluate the response, correct misconceptions, explain weak points, and update the vault afterward.

