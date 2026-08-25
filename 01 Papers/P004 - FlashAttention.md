---
id: P004
type: paper
kg_schema: 1
title: "FlashAttention: Fast and Memory-Efficient Exact Attention with IO-Awareness"
short_title: FlashAttention
authors:
  - Tri Dao
  - Daniel Y. Fu
  - Stefano Ermon
  - Atri Rudra
  - Christopher Ré
year: 2022
venue: NeurIPS
status: lesson-created
date_studied: 2026-07-18
difficulty: intermediate-advanced
score:
assessment_status: formative-evaluated
last_evaluated: 2026-07-19
mastery_state: reconstructed-with-gaps
evaluation_notes:
  - "[[EV-F-P004-2026-07-19 - FlashAttention Formative Assessment]]"
paper_type: recent-high-impact-systems
topics:
  - transformer
  - exact-attention
  - gpu-memory-hierarchy
  - io-complexity
  - kernel-fusion
  - long-context
zotero_key:
doi: "10.48550/arXiv.2205.14135"
arxiv_id: "2205.14135"
previous_paper: "[[P003 - FedProx]]"
next_paper: "[[P005 - Mamba]]"
requires:
  - "[[Self-Attention]]"
  - "[[GPU Memory Hierarchy]]"
  - "[[IO Complexity]]"
introduces:
  - "[[FlashAttention]]"
addresses:
  - "[[Quadratic Attention Complexity]]"
uses:
  - "[[Transformer]]"
  - "[[Long Range Arena]]"
related_to:
  - "[[P001 - Attention Is All You Need]]"
  - "[[Online Softmax]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P004/P004-fig01-original-architecture.png"
review_1: 2026-07-19
review_2: 2026-07-25
review_3: 2026-08-17
---

# Central idea

## 1) Paper identification and why it matters

**Paper:** *FlashAttention: Fast and Memory-Efficient Exact Attention with IO-Awareness* by Tri Dao, Daniel Y. Fu, Stefano Ermon, Atri Rudra, and Christopher Ré, NeurIPS 2022. Primary sources: [official NeurIPS record](https://proceedings.neurips.cc/paper_files/paper/2022/hash/67d57c32e20fd0a7a302cb81d36e40d5-Abstract.html), [official PDF](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf), [arXiv:2205.14135](https://arxiv.org/abs/2205.14135), and the [official implementation](https://github.com/Dao-AILab/flash-attention).

The paper's central insight is that attention can be slow because of data movement, not only because of arithmetic. Standard implementations write the `N x N` score and probability matrices to GPU high-bandwidth memory (HBM), then read them again. FlashAttention computes the same dense attention function block by block in fast on-chip SRAM, using online softmax and recomputation so those quadratic intermediates are never materialized in HBM. The dense method still performs `O(N^2 d)` arithmetic, but it requires much less HBM traffic and only `O(N)` additional memory beyond inputs and output [Theorems 1-2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=5).

This is the right next paper after [[P001 - Attention Is All You Need]], [[P002 - FedAvg]], and [[P003 - FedProx]] because it joins model mathematics with systems reality. The federated papers showed that communication and device heterogeneity change learning behavior; FlashAttention shows that, inside one accelerator, memory hierarchy can similarly decide whether a mathematically attractive method is operationally fast.

### Learning objectives

After the lesson, Mihai should be able to:

- distinguish FLOP complexity, memory capacity, memory bandwidth, and HBM I/O complexity;
- trace a tiled FlashAttention forward pass without constructing the full attention matrix;
- explain why online softmax produces the exact global softmax across separately processed blocks;
- interpret the reported speedups without confusing kernel speed, end-to-end training speed, or quality gains;
- identify hardware, portability, distributed-training, and long-context limitations; and
- design an evaluation that separates kernel optimization from model, data, and communication effects.

# Context

## 2) Prerequisites and key concepts

- **Scaled dot-product attention:** for `Q,K,V in R^(N x d)`, compute scores `S = QK^T / sqrt(d)`, row-wise probabilities `P = softmax(S)`, and output `O = PV`. The FlashAttention paper omits the scale in some algebra for clarity; it does not change the tiling idea.
- **HBM:** large off-chip GPU memory. It is high bandwidth relative to host memory but much slower than on-chip storage.
- **SRAM/shared memory:** small, fast memory close to GPU compute units. Blocks must fit here.
- **Kernel fusion:** combining several operations into one GPU kernel so intermediate tensors need not make round trips through HBM.
- **Tiling:** partitioning matrices into blocks sized for fast memory.
- **Online softmax:** merging partial row maxima and exponential sums so softmax can be computed incrementally and stably.
- **Recomputation:** recalculating a cheap intermediate during the backward pass instead of saving and later reading it.
- **Exact versus approximate attention:** exact FlashAttention changes execution order but computes dense softmax attention mathematically; block-sparse FlashAttention deliberately skips blocks and is approximate.

## 3) Historical and technical context

The Transformer made attention the central sequence operation, but dense attention creates an `N x N` intermediate and therefore has quadratic arithmetic and conventional-memory costs in sequence length [[P001 - Attention Is All You Need]]. Before FlashAttention, efficient-attention research often changed the model computation using sparsity, low-rank projections, or kernel approximations. Examples include [Reformer](https://arxiv.org/abs/2001.04451), [Linformer](https://arxiv.org/abs/2006.04768), [Performer](https://arxiv.org/abs/2009.14794), and [Longformer](https://arxiv.org/abs/2004.05150).

The authors argue that FLOP reduction alone did not guarantee wall-clock improvement because memory traffic and framework overhead could dominate. A close precursor showed that self-attention need not require quadratic memory, but FlashAttention combined tiling, stable online normalization, recomputation, I/O analysis, and a fused CUDA implementation to target both memory and measured runtime. The systems framing is consistent with the earlier observation that data movement is often central to Transformer performance [Ivanov et al., MLSys 2021](https://proceedings.mlsys.org/paper_files/paper/2021/hash/bc86e95606a6392f51f95a8de106728d-Abstract.html).

# Problem

## 4) Problem addressed

**Authors' formulation:** compute `O = softmax(QK^T)V` exactly while reducing reads and writes between HBM and SRAM, avoiding quadratic intermediate storage, and retaining a workable backward pass.

**Practical formulation:** a standard attention pipeline may launch separate kernels for matrix multiplication, masking, softmax, dropout, and the final matrix multiplication. Each stage writes and rereads large intermediates. Long contexts therefore run out of memory or spend substantial time moving data even when the GPU has ample arithmetic throughput.

# Challenges identified

## 5) Challenges identified

1. **Softmax is globally coupled across each row.** A block cannot be normalized correctly without accounting for scores in all other blocks.
2. **Backpropagation usually wants quadratic intermediates.** Saving `S` or `P` defeats the memory goal; recomputing naively could be slower.
3. **Fast SRAM is tiny.** Tile sizes must respect shared-memory and register constraints.
4. **Fewer FLOPs are not the same as faster execution.** Approximate methods may add kernel launches, irregular access, or operations poorly matched to GPU hardware.
5. **Evidence must span levels.** A faster attention microkernel does not automatically imply the same speedup for an entire model or better predictive quality.

# Research gap

## 6) Related literature and what gap remained

Approximate methods changed the attention computation to lower asymptotic arithmetic. Memory-efficient exact work showed that quadratic storage was avoidable. GPU systems work established the importance of locality and fusion. What remained was a single method that:

- preserved exact dense attention;
- explicitly optimized HBM-SRAM traffic;
- supplied an I/O-complexity analysis and lower-bound result;
- implemented both forward and backward passes as fused CUDA kernels; and
- demonstrated microkernel, end-to-end training, memory, and long-context results.

The gap was therefore not a new attention rule, but an execution algorithm connecting mathematical equivalence to hardware-aware performance. This distinction is central to the authors' argument in the [introduction and Figure 1](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=2).

# Proposed solution

## 7) Proposed solution

FlashAttention uses four mutually supporting ideas:

1. tile `Q`, `K`, and `V` so working blocks fit in SRAM;
2. maintain per-row running maxima and exponential sums to merge softmax blocks exactly;
3. fuse score computation, masks, softmax, dropout, and value aggregation in one CUDA kernel; and
4. retain only the output and normalization statistics, then recompute score/probability tiles during backpropagation.

**Authors' claim:** these choices reduce HBM accesses enough that performing extra FLOPs during recomputation is faster than reading saved quadratic intermediates. **Tutor interpretation:** this is a concrete example of trading an abundant resource (GPU arithmetic) for a scarce one (memory bandwidth and capacity).

# Architecture

## 8) Architecture and system design

For each `K_j,V_j` column tile, the original algorithm loads that tile from HBM into SRAM. It then iterates through `Q_i` row tiles. For every `(i,j)` pair, it computes the local score tile, local stable softmax statistics, and a partial weighted-value result. It rescales the previous result when a new running maximum appears, writes the updated output/statistics to HBM, and continues. At no point is the full `N x N` attention matrix stored in HBM [Algorithm 1](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=5).

The paper's formal I/O result is for a single GPU. It does not design inter-GPU collectives, cluster scheduling, federated communication, privacy, or fault tolerance. These remain separate system layers.

# Figures and Diagrams

## Primary figure

![[99 Assets/Diagrams/P004/P004-fig01-original-architecture.png]]

**Caption:** Figure 1 contrasts the GPU memory hierarchy, the tiled HBM-SRAM dataflow, and the authors' GPT-2 attention-kernel timing. The figure reports a `7.6x` attention-computation speedup over their PyTorch implementation for the depicted setting.

**Primary source:** [official NeurIPS PDF, Figure 1, page 2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=2).

**Provenance:** cropped original; rendered and visually verified from the official proceedings PDF on 2026-07-18.

**Why it matters:** the dotted `N x N` matrix is the object FlashAttention refuses to materialize in HBM. The right-hand bar is a kernel-level result, not the end-to-end GPT-2 training speedup.

# Core equations

## 9) Algorithms, equations, or mechanisms

Standard attention is

$$
S = \frac{QK^\top}{\sqrt d},\qquad P=\operatorname{softmax}(S),\qquad O=PV.
$$

For a score block, keep a row maximum `m`, shifted-exponential sum `ell`, and current normalized output `O`. Given a new block with maximum `m_t`, sum `ell_t`, and unnormalized contribution `P_t V_t`, merge with

$$
m_{new}=\max(m,m_t),
$$

$$
\ell_{new}=e^{m-m_{new}}\ell + e^{m_t-m_{new}}\ell_t,
$$

$$
O_{new}=\frac{e^{m-m_{new}}\ell O + e^{m_t-m_{new}}P_tV_t}{\ell_{new}}.
$$

These rescaling factors put old and new exponentials under one global maximum, preserving numerical stability and exact normalization.

**Worked example:** split scores `[2,1,3,0]` into `[2,1]` and `[3,0]`. Block 1 has `m=2`, `ell=1+e^-1=1.3679`; block 2 has `m_t=3`, `ell_t=1+e^-3=1.0498`. The merge gives `m_new=3` and `ell_new=e^-1(1.3679)+1.0498=1.5530`, exactly the direct stable sum `e^-1+e^-2+1+e^-3`. Processing blocks did not approximate softmax.

**Memory example:** with `N=4096`, one dense attention matrix contains `16,777,216` elements. At FP16 that is `32 MiB` per head for one matrix; 32 heads would be about `1 GiB`, before gradients and other intermediates. FlashAttention stores tiled intermediates on-chip and keeps only linear-size normalization statistics and output in HBM.

The paper proves `O(N^2 d)` FLOPs and `O(N)` additional memory beyond inputs/output. Under its memory model, standard attention needs `Theta(Nd+N^2)` HBM accesses, while FlashAttention needs `Theta(N^2 d^2/M)`, where `M` is SRAM capacity in consistent element units [Theorems 1-2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=5).

**Control tradeoff:** larger tiles can reduce HBM passes, but they consume more SRAM/registers. The paper observes decreasing runtime up to a point; beyond a block size near 256 in its experiment, other arithmetic costs dominate, and still larger blocks may not fit [Figure 2 discussion](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=6).

# Experimental setup

## 10) Implementation and experimental setup

- The original implementation uses custom CUDA and fuses attention operations into one kernel.
- A controlled Figure 2 comparison uses one A100 GPU, sequence length 1024, head dimension 64, 16 heads, batch size 64, key-padding mask, and no dropout.
- BERT-large is trained on Wikipedia from the same MLPerf initialization to 72.0% masked-language-modeling accuracy; times are averaged over 10 runs on eight A100 GPUs.
- GPT-2 small and medium are trained on OpenWebText on eight A100 GPUs and compared with Hugging Face and Megatron-LM implementations.
- LRA uses task sequence lengths from 1024 to 4096 and follows prior benchmark settings.
- Long-document classification uses pretrained RoBERTa with repeated positional embeddings on MIMIC-III and ECtHR.
- Path-X and Path-256 transfer from Path-64 using spatial interpolation of positional embeddings.

These details come from [Sections 4.1-4.3 and Tables 1-6](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=6). The maintained repository has evolved beyond the 2022 code, so current installation requirements should not be retroactively treated as the paper's experimental configuration [official repository](https://github.com/Dao-AILab/flash-attention).

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

| Item | Role | Main metric |
| --- | --- | --- |
| Wikipedia / MLPerf BERT | matched end-to-end training target | minutes to 72.0% MLM accuracy |
| OpenWebText / GPT-2 | language-model training | perplexity and training days |
| [[Long Range Arena]] | long-sequence quality and speed | task accuracy, average accuracy, speedup |
| MIMIC-III and ECtHR | long-document classification | micro-F1 versus context length |
| Path-X and Path-256 | extreme sequence feasibility | classification accuracy |
| A100 microbenchmarks | kernel efficiency | forward/backward milliseconds, HBM traffic, memory footprint |

Baselines include PyTorch and Megatron exact-attention implementations; Hugging Face and Megatron-LM end-to-end GPT-2; and approximate/sparse methods such as Linformer, Performer, Reformer, Local Attention, Smyrf, and OpenAI Sparse Attention. Comparisons are not all interchangeable: some preserve the dense function, others change it.

# Results

## 12) Results and what they actually demonstrate

### Authors' reported results

- In the controlled Figure 2 setting, standard attention performs 66.6 GFLOPs, transfers 35.3 GB to/from HBM, and takes 35.1 ms; FlashAttention performs more arithmetic, 75.2 GFLOPs, but transfers 4.4 GB and takes 11.7 ms [Figure 2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=6).
- BERT-large reaches the target in `17.4 +/- 1.4` minutes versus `20.0 +/- 1.5` for the NVIDIA MLPerf 1.1 implementation. The ratio is about `1.15x`, which the authors report as 15% faster [Table 1](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=7).
- GPT-2 small reaches perplexity 18.2 in 2.7 days versus 9.5 days for Hugging Face and 4.7 days for Megatron-LM; GPT-2 medium reaches perplexity 14.2 in 6.9 versus 21.0 and 11.5 days [Table 2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=7).
- On LRA, dense FlashAttention reports 2.4x speedup with average accuracy 59.8 versus 59.3 for the standard Transformer; block-sparse FlashAttention reports 2.8x and 59.6 [Table 3](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=7).
- GPT-2 small with 4K context reaches perplexity 17.2 in 3.6 days, compared with Megatron-LM at 1K context, perplexity 18.2 in 4.7 days [Table 4](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=8).
- Increasing context from 512 to 16K raises MIMIC-III micro-F1 from 52.8 to 57.1; ECtHR peaks at 80.7 for 8K versus 72.2 at 512, then drops to 79.2 at 16K [Table 5](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=8).
- Dense FlashAttention reaches 61.4% on Path-X; block-sparse reaches 63.1% on Path-256 [Table 6](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=8).
- The attention benchmark reports up to 3x speed over PyTorch exact attention and up to 20x lower memory footprint than exact baselines in tested A100 settings [Figure 3 and Section 4.3](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=9).

### Tutor interpretation

The strongest causal evidence is the controlled comparison showing that more FLOPs plus much less HBM traffic yields lower runtime. End-to-end results show the kernel improvement survives integration, but speedup varies because attention is only part of total training. Quality improves only when saved resources are reinvested in longer context; exact FlashAttention at the same model definition is intended to preserve quality, not improve it by itself.

# What the results demonstrate

- Data movement can dominate attention runtime on the evaluated GPUs.
- Dense attention can be exact while its additional memory scales linearly in sequence length.
- Kernel-level benefits can produce meaningful end-to-end training reductions.
- Longer feasible contexts can improve some tasks, but the best length is data-dependent.

# What the results do not demonstrate

- They do not remove dense attention's quadratic FLOPs.
- They do not guarantee the same speedup on every GPU, accelerator, precision, sequence length, or framework.
- They do not show that longer context always improves quality; ECtHR declines from 8K to 16K.
- They do not isolate a universal architectural advantage over non-Transformer sequence models.
- They do not solve cluster communication, federated privacy, fairness, or device heterogeneity.

# Assumptions

- The exact method assumes blocks and running statistics can fit in available on-chip resources.
- The I/O analysis models transfers between one GPU's HBM and SRAM.
- Reported comparisons assume the cited implementations and tuning are representative.
- Quality comparisons involving longer context change the amount of information visible to the model.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

The authors explicitly identify custom CUDA engineering and limited portability across GPU architectures, the absence of multi-GPU I/O analysis, and the need to extend I/O awareness beyond attention [Section 5](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=9).

Additional critical points:

- Mathematical exactness does not imply bitwise identity under floating-point reordering; numerical tolerance and training stability should be tested.
- Tiny sequences or unfavorable shapes may not amortize launch and tiling overhead.
- Large tiles reduce passes but can cause register pressure, lower occupancy, or failure to fit.
- The dense method remains expensive at extremely long `N`; block sparsity changes the computation and may lose quality if its pattern is unsuitable.
- Most headline experiments use A100 GPUs, so deployment on CPUs, edge accelerators, older GPUs, or heterogeneous fleets needs fresh measurement.
- Longer-context quality results combine an implementation improvement with a changed information budget and sometimes positional-embedding interpolation.

# My understanding

Pending Mihai's assessment response.

# Misconceptions corrected

Pending Mihai's assessment response. A misconception deliberately tested today is: "linear memory" does not mean "linear compute."

# Conclusions and practical implications

## 14) Conclusions and practical implications

**Authors' conclusion:** I/O awareness, tiling, fusion, and recomputation make exact attention faster and more memory-efficient, enabling longer contexts and motivating I/O-aware deep learning more broadly.

**Practical implication:** profile memory traffic and end-to-end latency before changing model mathematics. A fused exact kernel is often the lowest-risk optimization because it preserves the intended attention function. Still, deployment decisions must be benchmarked on the actual accelerator, tensor shapes, masking, precision, and surrounding distributed stack.

# Connections

## 15) Connections to previous papers and how the area is evolving

- **P001:** FlashAttention computes the same self-attention introduced in [[P001 - Attention Is All You Need]] but changes its execution schedule and memory behavior.
- **P002/P003:** [[P002 - FedAvg]] and [[P003 - FedProx]] optimize communication rounds and local objectives across devices; FlashAttention optimizes HBM-SRAM movement within a device. A cloud-fog-edge system may need both levels simultaneously.
- **Evolution:** [FlashAttention-2](https://arxiv.org/abs/2307.08691) improves parallelism and work partitioning while preserving exactness. [FlashAttention-3](https://arxiv.org/abs/2407.08608) targets Hopper GPUs using asynchronous execution and low precision. This progression illustrates that algorithm-hardware co-design is continuous: a kernel optimal for one generation may leave performance unused on the next.
- **Learning progression:** no assessment answers are recorded for P001-P003, so the questions revisit attention shapes, exactness, system bottlenecks, and evidence interpretation rather than assuming those foundations are mastered.

# Compact glossary

## 16) Compact glossary

- **HBM:** large GPU memory outside the compute cores; fast but slower than on-chip SRAM.
- **SRAM/shared memory:** small on-chip memory used for reusable tiles.
- **Tiling:** processing matrix blocks sized for fast memory.
- **I/O complexity:** asymptotic count of transfers between memory levels.
- **Kernel fusion:** executing several operations in one kernel to avoid intermediate HBM traffic.
- **Online softmax:** stable incremental computation of softmax normalization.
- **Recomputation:** recalculating intermediates instead of saving/loading them.
- **Exact attention:** same mathematical dense softmax attention, apart from finite-precision effects.
- **Block sparsity:** skipping predefined attention tiles; an approximation unless skipped entries are truly irrelevant.
- **Memory-bound:** runtime limited mainly by data movement rather than arithmetic throughput.

# Open questions

- How should an I/O model include HBM, SRAM, GPU-GPU links, host memory, and network communication simultaneously?
- Can a compiler choose tile sizes, fusion boundaries, and recomputation automatically for heterogeneous accelerators?
- When does longer context provide real signal rather than extra noise or position-distribution shift?
- How should exact and sparse attention be selected dynamically under latency and energy constraints?

# Applied relevance

For intelligent infrastructure, a cloud trainer may use A100/H100-class GPUs while fog nodes use smaller accelerators and edge devices use CPUs or NPUs. FlashAttention should therefore be treated as a capability selected by hardware and workload, not a universal toggle. The same deployment needs separate measurements of kernel time, device memory, inter-node communication, energy, and task quality.

# Assessment

> [!success] Formative evaluation recorded
> Mihai's 2026-07-19 answers, corrections, dimension profile, and reassessment plan are stored in [[EV-F-P004-2026-07-19 - FlashAttention Formative Assessment]]. Current evidence supports the core I/O-aware motivation, with targeted revision needed for online-softmax exactness, bottleneck diagnosis, exact-versus-sparse comparison, fallbacks, and controlled ablations.

## 17) Five learning questions of increasing difficulty

1. What does FlashAttention avoid materializing in HBM, and is its dense arithmetic complexity still quadratic in sequence length?
2. Why can recomputing attention blocks during backpropagation be faster than reading saved blocks from HBM?
3. Explain how running maxima and exponential sums let two score blocks produce the exact global softmax.
4. Figure 2 gives FlashAttention more GFLOPs but lower runtime. What bottleneck does this diagnose, and what additional evidence would you want on a different GPU?
5. Compare three options for a 32K-context service: standard dense attention, exact FlashAttention, and block-sparse FlashAttention. Discuss correctness, memory, latency, kernel availability, and quality risk.

## 18) Applied design or reasoning exercise

Design a hierarchical cloud-fog-edge video-event system. The cloud trains a Transformer on 16K-token event sequences using eight data-center GPUs; 10 fog nodes perform 4K-token adaptation on mixed accelerator models; edge devices run short-window inference and participate in federated updates.

Specify:

- where standard attention, exact FlashAttention, or sparse attention should run and why;
- the measurements required at kernel, model, node, and network levels;
- a fallback for devices without a supported fused kernel;
- how you will verify numerical/quality equivalence for exact kernels;
- one ablation separating attention-kernel gains from distributed-communication gains; and
- one energy or thermal metric relevant to the fog tier.

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | terms confused | recalls HBM/SRAM | defines both | links hierarchy to runtime | predicts workload effects |
| Mechanism | cannot trace flow | says "tiling" | traces blocks | explains online softmax | derives merge and backward tradeoff |
| Evidence | repeats headline | gives one number | separates kernel/model metrics | interprets controls | identifies missing evidence |
| Critical analysis | assumes universal win | names one caveat | distinguishes exact/sparse | maps failure modes | proposes mitigations/tests |
| Applied reasoning | incomplete | generic design | workable placement | justified metrics/fallback | clean multi-level ablation |

> Answer Questions 1-5 and the applied exercise in your own words before requesting explanations. Mark which statements come from the paper and which are your deployment assumptions. The answer key remains hidden until you respond.

# Flashcards

- FlashAttention is exact dense attention with I/O-aware tiling; it reduces additional memory, not dense `O(N^2 d)` arithmetic. #card
- Online softmax merges blocks by tracking a running row maximum and shifted exponential sum. #card
- More FLOPs can run faster when recomputation replaces expensive HBM traffic. #card
- Kernel speedup, end-to-end speedup, and quality improvement are different claims requiring different controls. #card

# Review schedule

- First review: `2026-07-19`
- Second review: `2026-07-25`
- Third review: `2026-08-17`
- [ ] #task Complete Day 1 review for [[P004 - FlashAttention]] ⏳ 2026-07-19
- [ ] #task Complete Day 7 review for [[P004 - FlashAttention]] ⏳ 2026-07-25
- [ ] #task Complete Day 30 review for [[P004 - FlashAttention]] ⏳ 2026-08-17
