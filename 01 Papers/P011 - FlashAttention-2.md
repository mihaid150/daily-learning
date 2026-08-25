---
id: P011
type: paper
kg_schema: 1
title: "FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning"
short_title: FlashAttention-2
authors:
  - Tri Dao
year: 2024
venue: ICLR
status: lesson-created
date_studied: 2026-08-17
difficulty: advanced
score:
paper_type: recent-high-impact-systems
topics:
  - transformer
  - exact-attention
  - gpu-parallelism
  - work-partitioning
  - kernel-optimization
zotero_key:
doi: "10.48550/arXiv.2307.08691"
arxiv_id: "2307.08691"
previous_paper: "[[P010 - Client-Edge-Cloud Hierarchical Federated Learning]]"
next_paper: "[[P012 - PagedAttention]]"
requires:
  - "[[P004 - FlashAttention]]"
  - "[[GPU Memory Hierarchy]]"
  - "[[IO Complexity]]"
introduces:
  - "[[FlashAttention-2]]"
extends:
  - "[[P004 - FlashAttention]]"
addresses:
  - "[[Quadratic Attention Complexity]]"
uses:
  - "[[Transformer]]"
related_to:
  - "[[P009 - Orca]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P011/P011-fig01-original-work-partitioning.png"
review_1: 2026-08-18
review_2: 2026-08-24
review_3: 2026-09-16
---

# Central idea

## 1) Paper identification and why it matters

**Paper:** *FlashAttention-2: Faster Attention with Better Parallelism and Work Partitioning*, Tri Dao, ICLR 2024. Primary sources: [arXiv](https://arxiv.org/abs/2307.08691), [official PDF](https://tridao.me/publications/flash2/flash2.pdf), [OpenReview](https://openreview.net/forum?id=mZn2Xyh9Ec), and [official code](https://github.com/Dao-AILab/flash-attention).

**Short FlashAttention recap:** ordinary attention materializes the `N x N` score/probability matrices in GPU HBM. [[P004 - FlashAttention]] instead tiles `Q`, `K`, and `V` into on-chip SRAM, merges blockwise softmax statistics exactly, and recomputes tiles in backward. It preserves dense attention and `O(N^2 d)` arithmetic, but cuts HBM traffic and auxiliary storage.

FlashAttention-2 asks why that already efficient kernel still achieved only about 25-40% of peak A100 throughput. Its answer is work placement: too little thread-block parallelism for long-sequence/small-batch workloads, expensive non-matmul instructions, and avoidable communication between warps.

### Learning objectives

- Recap why FlashAttention is exact and memory-efficient.
- Distinguish thread blocks, warps, occupancy, shared memory, and registers.
- Explain all three FlashAttention-2 changes and their bottlenecks.
- Interpret kernel TFLOPs/s separately from end-to-end training throughput.
- Select safe tile sizes and design a hardware-portability test.

# Context

## 2) Prerequisites and key concepts

- **Attention:** `O = softmax(QK^T)V`, with `Q,K,V in R^(N x d)` per head.
- **Thread block:** a group of GPU threads scheduled together on one streaming multiprocessor (SM).
- **Warp:** 32 threads executing together; the studied kernels typically use 4 or 8 warps per block.
- **Occupancy:** how fully GPU execution resources are populated with runnable work.
- **Shared memory/SRAM:** fast on-chip storage shared by warps in a block.
- **Registers:** fastest per-thread storage, but limited; excess demand causes register spilling to slower memory.
- **Tensor Cores:** specialized matrix-multiply units. On A100, the paper cites 312 TFLOPs/s FP16/BF16 matmul versus 19.5 TFLOPs/s FP32 non-matmul peak.

## 3) Historical and technical context

The 2022 FlashAttention paper made exact attention I/O-aware. But removing the largest HBM bottleneck exposed secondary bottlenecks inside the kernel. FlashAttention-2 therefore represents a shift from algorithmic I/O complexity to scheduling and work partitioning. The paper also credits Phil Tillet's Triton fused-attention implementation for the loop-order and sequence-parallel ideas.

# Problem

## 4) Problem addressed

**Authors' formulation:** make exact FlashAttention closer to GEMM efficiency without changing its mathematical output or linear auxiliary-memory property.

**Practical formulation:** long sequences often force small batches. Parallelizing only across batch and heads may then leave many SMs idle, while the original split-K warp scheme adds shared-memory writes, synchronization, and reductions.

# Challenges identified

## 5) Challenges identified

1. Softmax needs scalar exponentials, maxima, sums, and rescaling that are much costlier per FLOP than Tensor Core matmuls.
2. Long-sequence training reduces batch size, shrinking the original scheduling grid.
3. Warps must cooperate without turning shared memory and barriers into the new bottleneck.
4. Larger tiles reduce data movement but raise shared-memory and register demand.
5. Kernel gains may be diluted by the rest of model training.

# Research gap

## 6) Related literature and what gap remained

[[P004 - FlashAttention]] solved the dominant HBM-materialization problem; online-softmax work enabled exact blockwise normalization; Triton demonstrated an alternative loop order. What remained was a consolidated exact algorithm and CUDA implementation that reduced non-matmul work, increased sequence-dimension parallelism, improved warp partitioning, and measured both kernel and end-to-end effects.

# Proposed solution

## 7) Proposed solution

FlashAttention-2 makes three changes:

1. **Algorithmic cleanup:** maintain an unnormalized output accumulator and divide once at the end; save only row-wise log-sum-exp for backward.
2. **Thread-block parallelism:** in forward, assign independent query-row blocks to blocks; in backward, assign key/value column blocks and atomically accumulate `dQ`.
3. **Warp partitioning:** split `Q` across warps while sharing `K,V`, so each warp owns an output-row slice and avoids the original cross-warp output reduction.

**Authors' claim:** these changes deliver roughly `2x` FlashAttention throughput and 50-73% of A100 theoretical peak. **Tutor interpretation:** the paper optimizes the mapping of the same exact computation onto the GPU, not the attention function itself.

# Architecture

## 8) Architecture and system design

For each query-row tile, a thread block holds the relevant state and loops over `K,V` column tiles. Independent row tiles can run on different SMs. Within a block, each warp receives distinct `Q` rows but accesses common `K,V`. It computes its own `QK^T` and corresponding output rows, eliminating the shared-memory reduction required when `K,V` were divided among warps.

This is a single-kernel/single-accelerator design. It does not schedule multiple GPUs, optimize network collectives, choose model parallelism, or alter attention sparsity.

# Figures and Diagrams

## Primary figure

![[99 Assets/Diagrams/P011/P011-fig01-original-work-partitioning.png]]

**Caption:** Figure 3, “Work partitioning between different warps in the forward pass.” FlashAttention splits `K,V`; FlashAttention-2 splits `Q` so output slices no longer require inter-warp reduction.

**Primary source:** [official paper, Figure 3, page 9](https://tridao.me/publications/flash2/flash2.pdf#page=9).

**Provenance:** cropped original, rendered from the official PDF and visually verified on 2026-08-17.

**Why it matters:** it makes the central optimization concrete: the mathematics is unchanged, but ownership of tensor slices determines synchronization and SRAM traffic.

# Core equations

## 9) Algorithms, equations, or mechanisms

For score blocks `S_i^(j)=Q_i K_j^T`, FlashAttention-2 maintains per-row maximum `m`, exponential sum `ell`, and an unnormalized output `O_tilde`:

$$m^{(j)}=\max(m^{(j-1)},\operatorname{rowmax}(S^{(j)})),$$

$$\ell^{(j)}=e^{m^{(j-1)}-m^{(j)}}\ell^{(j-1)}+\operatorname{rowsum}(e^{S^{(j)}-m^{(j)}}),$$

$$\widetilde O^{(j)}=e^{m^{(j-1)}-m^{(j)}}\widetilde O^{(j-1)}+e^{S^{(j)}-m^{(j)}}V_j,$$

$$O=\operatorname{diag}(\ell^{(last)})^{-1}\widetilde O^{(last)},\qquad L=m^{(last)}+\log \ell^{(last)}.$$

Only `L` is stored for backward normalization. The computation remains exact, uses `O(N^2 d)` FLOPs, and needs `O(N)` additional memory beyond inputs/output.

**Worked shape example:** let `N=8192`, `d=128`, and `B_r=B_c=128`. There are 64 query-row tiles and 64 key/value tiles. One score tile is only `128 x 128`, while the full score matrix would contain `8192^2 = 67,108,864` elements. Scheduling the 64 row tiles independently adds up to 64 thread-block work units per batch-head pair.

**Control tradeoff:** the paper usually chooses tile dimensions from `{64,128} x {64,128}`. Larger tiles reduce shared-memory loads/stores but consume more registers/SRAM. Past the useful point, spilling slows the kernel or the kernel cannot launch.

# Experimental setup

## 10) Implementation and experimental setup

- GPU benchmark: one A100 80GB SXM4.
- Sequence lengths: 512 through 16K; batch adjusted to keep 16K total tokens.
- Hidden size: 2048; head dimensions 64 or 128 (32 or 16 heads); causal and non-causal settings.
- Baselines: PyTorch standard attention, original FlashAttention, xFormers, and Triton FlashAttention.
- End-to-end: GPT-style 1.3B and 2.7B models, 2K or 8K context, on eight A100 80GB GPUs.
- Metrics: attention forward/backward TFLOPs/s, training TFLOPs/s/GPU, and model FLOPs utilization.

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

| Item | Role | Important detail |
| --- | --- | --- |
| Synthetic attention shapes | Kernel benchmark | fixed 16K tokens per batch across sequence lengths |
| GPT-style training | Integration test | 1.3B/2.7B models; 2K/8K contexts; 8xA100 |
| FlashAttention | Main predecessor | same exact-attention family |
| PyTorch/xFormers/Triton | Systems baselines | implementation and kernel comparisons |
| TFLOPs/s and MFU | Efficiency metrics | depend on the FLOP-count convention |

# Results

## 12) Results and what they actually demonstrate

### Authors' reported results

- Kernel benchmarks: `1.7-3.0x` faster than original FlashAttention, `1.3-2.5x` faster than Triton FlashAttention, and `3-10x` faster than standard PyTorch attention across tested settings.
- Peak attention performance reaches about 230 TFLOPs/s, or 73% of theoretical A100 peak.
- End-to-end GPT training reaches up to 225 TFLOPs/s/GPU (72% MFU), up to `1.3x` over FlashAttention and `2.8x` over the no-FlashAttention baseline.
- For GPT-3 2.7B at 8K context, Table 1 reports 80 TFLOPs/s without FlashAttention, 175 with FlashAttention, and 225 with FlashAttention-2.

### Tutor interpretation

The evidence strongly supports better GPU utilization on the tested A100 workloads. The smaller end-to-end gain over FlashAttention (`up to 1.3x`) is expected: attention is only one component of training. “Up to” figures should not be treated as universal latency multipliers.

# What the results demonstrate

- Work partitioning can matter almost as much as the high-level I/O algorithm.
- More scheduling parallelism helps when batch/head parallelism is insufficient.
- Reducing shared-memory communication can materially improve exact attention throughput.
- Kernel improvements survive integration into multi-GPU GPT training.

# What the results do not demonstrate

- They do not remove quadratic dense-attention arithmetic.
- They do not establish identical gains on every GPU, edge accelerator, shape, framework, or inference workload.
- They do not improve model quality at fixed attention semantics.
- They do not isolate multi-GPU communication or serving-scheduler improvements.

# Assumptions

- The target GPU exposes a compatible hierarchy and efficient low-precision matmul.
- Tiles fit without harmful register spilling or shared-memory exhaustion.
- Reported TFLOPs/s conventions fairly represent useful work.
- Numerical differences from reordered floating-point operations remain within acceptable tolerance.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

- The paper centers on A100; H100 results use the same implementation without exploiting new Hopper instructions.
- Tile choices are manually tuned by head dimension.
- Backward sequence parallelism uses atomic additions to `dQ`, introducing synchronization and possible nondeterministic floating-point order.
- Small shapes may not expose enough work to amortize kernel complexity.
- Unusual head dimensions, masks, precisions, or devices may require fallback kernels.
- Exactness is mathematical; bitwise equality is not promised under floating-point reordering.

# My understanding

Complete after Mihai answers the assessment.

# Misconceptions corrected

Complete after Mihai answers the assessment.

# Conclusions and practical implications

## 14) Conclusions and practical implications

FlashAttention's recap is simple: avoid writing the quadratic attention matrix to HBM. FlashAttention-2's addition is equally important: once data movement is improved, allocate work so the GPU stays occupied and warps do not communicate unnecessarily. Engineers should benchmark the actual shape/hardware combination, validate output and gradients, and retain a fallback.

# Connections

## 15) Connections to previous papers and how the area is evolving

- **Extends:** [[P004 - FlashAttention]] from I/O-aware tiling to fine-grained GPU work partitioning.
- **Uses:** the exact attention of [[P001 - Attention Is All You Need]].
- **Serving connection:** [[P009 - Orca]] optimizes request/iteration scheduling at a higher system layer; FlashAttention-2 optimizes one kernel underneath it.
- **Contrast:** [[P005 - Mamba]] changes the sequence-model architecture to linear-time recurrence; FlashAttention-2 preserves dense quadratic attention.
- **Later direction:** Hopper-specific kernels, FP8, grouped-query attention, and compiler-generated kernels extend this hardware-aware line, but their results are outside this paper's evidence.

# Compact glossary

## 16) Compact glossary

- **Occupancy:** degree to which GPU execution resources have runnable work.
- **Warp:** 32 GPU threads executing together.
- **Thread block:** cooperating warps scheduled on one SM.
- **Split-K:** partitioning a matrix multiply along its reduction dimension, requiring result combination.
- **Register spilling:** moving excess register state to slower memory.
- **MFU:** model FLOPs utilization, realized throughput divided by theoretical peak under a FLOP convention.
- **Log-sum-exp:** stable softmax normalization statistic `m + log(ell)`.

# Open questions

- Can an autotuner choose tiles and warp layouts robustly across GPU generations and irregular attention shapes?
- How should kernel selection interact with serving schedulers and distributed sequence parallelism?

# Applied relevance

For a cloud-fog-edge ML system, FlashAttention-2 is most plausible on supported cloud GPUs. Fog accelerators may have different warp widths, SRAM, compilers, or no Tensor Cores, so the design needs capability detection, numerical tests, and a fallback. Any faster fog clients could also alter participation patterns in federated learning; kernel speed is not fairness neutrality.

# Assessment

## 17) Five learning questions of increasing difficulty

1. What does original FlashAttention avoid materializing, and what asymptotic arithmetic remains?
2. Why can long sequences cause low occupancy even when each attention operation is large?
3. Explain why splitting `Q` rather than `K,V` across warps reduces communication in the forward pass.
4. Diagnose a case where a larger tile makes the kernel slower even though it reduces shared-memory traffic.
5. Why does `2x` kernel speed over FlashAttention become only up to `1.3x` in end-to-end GPT training, and what measurements would verify the cause?

## 18) Applied design or reasoning exercise

Design attention-kernel selection for a cloud trainer (A100), two fog GPU classes, and CPU-only edge nodes. Specify: capability checks; exactness/gradient tolerances; tile or fallback choices; kernel, model, energy, and end-to-end metrics; and an ablation separating FlashAttention-2 gains from network/serving effects. Include one test for participation bias caused by faster fog nodes.

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | confused | names terms | defines terms | links hierarchy to bottleneck | predicts shape/hardware behavior |
| Mechanism | cannot trace | says “parallelism” | names 3 changes | traces block/warp ownership | explains forward/backward tradeoffs |
| Evidence | no numbers | repeats headline | separates kernel/end-to-end | scopes benchmarks | critiques FLOP conventions |
| Critical analysis | assumes universal win | one caveat | identifies limits | proposes mitigations | designs portability tests |
| Applied reasoning | incomplete | generic | workable mapping | justified metrics/fallback | clean multi-layer ablation |

> Answer Questions 1-5 and the applied exercise in your own words. I will evaluate the response, correct misconceptions, explain weak points, and update the vault afterward.

# Flashcards

Add only after assessment.

# Review schedule

- First review: 2026-08-18
- Second review: 2026-08-24
- Third review: 2026-09-16
