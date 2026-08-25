---
type: daily-lesson
paper: "[[P004 - FlashAttention]]"
date: 2026-07-18
daily_slot: 1
assessment_status: formative-evaluated
last_evaluated: 2026-07-19
mastery_state: reconstructed-with-gaps
evaluation_notes:
  - "[[EV-F-P004-2026-07-19 - FlashAttention Formative Assessment]]"
---

# Daily ML Paper Learning - FlashAttention

## 1) Paper identification and why it matters

**Paper:** *FlashAttention: Fast and Memory-Efficient Exact Attention with IO-Awareness*

**Authors:** Tri Dao, Daniel Y. Fu, Stefano Ermon, Atri Rudra, and Christopher Ré

**Venue/year:** NeurIPS 2022, Main Conference Track

**Primary sources:** [official NeurIPS record](https://proceedings.neurips.cc/paper_files/paper/2022/hash/67d57c32e20fd0a7a302cb81d36e40d5-Abstract.html), [official paper PDF](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf), [arXiv:2205.14135](https://arxiv.org/abs/2205.14135), and [official code](https://github.com/Dao-AILab/flash-attention).

FlashAttention asks a systems question about a familiar mathematical operation: what if attention is slow not merely because it performs many multiplications, but because it repeatedly moves a huge intermediate matrix through GPU memory? The method reorganizes exact dense attention into tiles that fit in fast on-chip memory. It never materializes the full `N x N` attention matrix in HBM, yet returns the same mathematical output. It retains `O(N^2 d)` dense arithmetic, but reduces HBM traffic and additional storage [Theorems 1-2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=5).

Why this paper now: P001 introduced the Transformer calculation; P002 and P003 showed how communication and heterogeneous devices shape federated learning. FlashAttention joins these tracks. It teaches that performance must be reasoned about at multiple levels: model mathematics, accelerator memory, kernel implementation, distributed communication, and end-to-end task quality.

### Learning objectives

By the end, you should be able to:

1. distinguish FLOPs, memory footprint, memory bandwidth, and I/O complexity;
2. trace FlashAttention's tiled forward and recomputed backward passes;
3. explain why block-wise online softmax remains exact;
4. separate kernel speedup, end-to-end speedup, and quality improvement;
5. identify when the paper's evidence transfers - and when it does not; and
6. design a hardware-aware attention evaluation for cloud-fog-edge infrastructure.

## 2) Prerequisites and key concepts

**Scaled dot-product attention.** For one head, let `Q,K,V in R^(N x d)`, where `N` is sequence length and `d` is head dimension:

$$
S=\frac{QK^\top}{\sqrt d},\qquad P=\operatorname{softmax}(S),\qquad O=PV.
$$

`S` and `P` are `N x N`; this is the problematic quadratic intermediate. The FlashAttention paper sometimes omits `1/sqrt(d)` in its algebra because the scaling can be folded into an input; the execution idea is unchanged.

**GPU memory hierarchy.** HBM is the GPU's large off-chip memory. On-chip SRAM/shared memory is far smaller but much faster. In the paper's A100 illustration, the hierarchy is roughly 40 GB HBM at 1.5 TB/s versus about 20 MB aggregate SRAM at an estimated 19 TB/s; exact capacities depend on the device and how memory is counted [Section 2.1 and Figure 1](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=2).

**Memory-bound operation.** A kernel is memory-bound when waiting for data movement limits runtime more than arithmetic throughput does. Reducing FLOPs then may help less than reducing transfers.

**Tiling.** Break matrices into blocks that fit in fast memory, reuse them there, and write only necessary results back.

**Kernel fusion.** Masking, softmax, dropout, and matrix multiplications are combined into one low-level kernel, avoiding HBM round trips between separate operations.

**Online softmax.** Track a row's running maximum and shifted exponential sum so separately processed score blocks can be combined into one stable global softmax.

**Recomputation.** During backpropagation, recalculate local score/probability tiles from `Q,K,V` rather than loading a saved quadratic matrix. This adds arithmetic but saves HBM traffic.

**Exact versus approximate.** Dense FlashAttention is mathematically exact attention with a new execution order. The paper's block-sparse extension skips tiles and therefore changes the computation.

## 3) Historical and technical context

The original Transformer made attention a general sequence primitive, but conventional dense implementations inherit quadratic score/probability matrices [[P001 - Attention Is All You Need]]. A major research direction tried to change the mathematical operation: sparse patterns in [Longformer](https://arxiv.org/abs/2004.05150) and [Reformer](https://arxiv.org/abs/2001.04451), low-rank projection in [Linformer](https://arxiv.org/abs/2006.04768), and kernel approximation in [Performer](https://arxiv.org/abs/2009.14794).

Those methods can lower asymptotic arithmetic, but the authors observe that many did not beat optimized dense attention in wall-clock time. Irregular access, extra operations, multiple kernel launches, and memory movement matter. Closely related exact work showed that self-attention need not use quadratic memory, while ML-systems research emphasized that Transformer performance is often dominated by movement rather than arithmetic [*Data Movement Is All You Need*, MLSys 2021](https://proceedings.mlsys.org/paper_files/paper/2021/hash/bc86e95606a6392f51f95a8de106728d-Abstract.html).

FlashAttention's historical importance is therefore its reframing: efficient attention is partly an algorithms-and-architecture problem, not only a new-model problem.

## 4) Problem addressed

**Formal problem:** compute

$$O=\operatorname{softmax}(QK^\top)V$$

exactly, using fewer transfers between GPU HBM and SRAM and without saving an `N x N` intermediate for backward propagation.

**Operational problem:** the common pipeline launches multiple kernels and stores intermediate `S` and `P` tensors in HBM. For long sequences, this consumes capacity and bandwidth. The GPU may spend a large share of time moving values that are used briefly and discarded.

The paper optimizes a single accelerator's attention kernel. It does not directly optimize Ethernet, InfiniBand, inter-GPU collectives, federated rounds, or client availability.

## 5) Challenges identified

1. **Global softmax normalization:** the denominator for one query depends on every key, even when keys are processed in different tiles.
2. **Numerical stability:** computing exponentials without subtracting a suitable maximum can overflow.
3. **Backward dependencies:** ordinary autograd retains `S` or `P`; that recreates quadratic storage.
4. **Tiny fast memory:** `Q`, `K`, `V`, partial output, and normalization statistics must fit into SRAM/register budgets.
5. **Hardware-aware scheduling:** theoretical FLOP savings can fail to become real speedups.
6. **Evaluation at several levels:** a fast kernel must be separated from whole-model training time and from gains caused by feeding the model more context.

## 6) Related literature and what gap remained

Three lines of work were incomplete on their own:

- approximate attention reduced arithmetic but changed the model function and sometimes lacked wall-clock gains;
- memory-efficient exact attention reduced saved intermediates but did not establish the same fused, I/O-aware system story; and
- general GPU locality/fusion principles did not supply a complete exact-attention forward/backward algorithm with learning experiments.

The remaining gap was an exact dense algorithm that combined tiling, online normalization, selective recomputation, a custom fused kernel, formal HBM-I/O analysis, and empirical validation from microbenchmarks through end-to-end training. The [official paper's introduction](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=2) makes this gap explicit.

## 7) Proposed solution

FlashAttention applies four coordinated transformations:

1. Partition `Q` into row tiles and `K,V` into column tiles.
2. Load one `K,V` tile and one `Q` tile into SRAM; compute only their local score block.
3. Merge local softmax statistics and weighted values into the running exact output.
4. Save output and normalization statistics, not the full scores/probabilities; recompute tiles on-chip during the backward pass.

The kernel also fuses masking, softmax, optional dropout, and the two matrix multiplications [Section 3.1](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=4).

**Authors' claim:** fewer HBM accesses make the method faster even though backward recomputation increases FLOPs. **Tutor interpretation:** the algorithm exchanges cheap arithmetic for expensive data movement. That exchange is profitable only when the workload is actually memory-bound on the target hardware.

## 8) Architecture and system design

![[99 Assets/Diagrams/P004/P004-fig01-original-architecture.png]]

**Provenance:** cropped original Figure 1, visually verified from the [official NeurIPS PDF, page 2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=2).

Read the middle panel as a nested loop:

1. Select a `K_j,V_j` column block and copy it from HBM to SRAM.
2. Iterate over `Q_i` row blocks.
3. Compute local scores `S_ij=Q_iK_j^T` in SRAM.
4. Compute the local maximum, shifted exponentials, and local sum.
5. Rescale and merge the previous output `O_i` with the new partial `P_ijV_j`.
6. Write only updated `O_i` and small statistics back to HBM.
7. Continue until all key/value blocks have contributed.

The dotted `N x N` matrix is conceptually present in the mathematical result but never resident as a complete HBM tensor. The right bar chart's `7.6x` is an attention-kernel result for the depicted GPT-2 setting, not a `7.6x` end-to-end model speedup.

Outside the design: multi-GPU communication, cluster failures, client selection, privacy, fairness, and edge-device scheduling.

## 9) Algorithms, equations, or mechanisms

For a row's previously processed blocks, maintain:

- `m`: maximum score seen so far;
- `ell`: sum of exponentials shifted by `m`; and
- `O`: the currently normalized weighted-value result.

For a new block, compute its maximum `m_t`, shifted sum `ell_t`, and unnormalized value contribution `P_tV_t`. Merge:

$$
m_{new}=\max(m,m_t),
$$

$$
\ell_{new}=e^{m-m_{new}}\ell+e^{m_t-m_{new}}\ell_t,
$$

$$
O_{new}=\frac{e^{m-m_{new}}\ell O+e^{m_t-m_{new}}P_tV_t}{\ell_{new}}.
$$

The exponentials rescale both blocks under the same new maximum. Thus the result is identical to stable softmax over their concatenation.

### Worked online-softmax example

Split scores `[2,1,3,0]` into blocks `[2,1]` and `[3,0]`.

- Block 1: `m=2`, `ell=1+e^-1=1.3679`.
- Block 2: `m_t=3`, `ell_t=1+e^-3=1.0498`.
- Merged maximum: `m_new=3`.
- Merged sum: `e^(2-3)*1.3679 + e^(3-3)*1.0498 = 1.5530`.

Direct stable evaluation gives `e^-1+e^-2+1+e^-3=1.5530`. The blocks have produced the exact denominator.

### Worked memory example

At `N=4096`, one `N x N` matrix has `16,777,216` elements. At two bytes per FP16 element, that is `32 MiB` for one matrix in one head. With 32 heads, one such materialized tensor is about `1 GiB`; training can require multiple intermediates and gradients. FlashAttention never stores the complete per-head matrix in HBM.

### Complexity result

The paper proves that dense FlashAttention performs `O(N^2 d)` FLOPs and uses `O(N)` additional memory beyond inputs/output. In its two-level memory model:

$$
\text{standard HBM accesses}=\Theta(Nd+N^2),
$$

$$
\text{FlashAttention HBM accesses}=\Theta\left(\frac{N^2d^2}{M}\right),
$$

where `M` is SRAM capacity in consistent units [Theorem 2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=5). Its lower-bound proposition says no exact algorithm can asymptotically beat that expression for every `M` across the stated range; do not overread this as a universal constant-factor optimum on all hardware.

### Main control: tile size

Larger tiles usually reduce repeated HBM passes, but demand more SRAM and registers. The paper's Figure 2 experiment shows runtime improving as tile size grows until other costs dominate; an oversized tile may not fit or may reduce occupancy [Figure 2 discussion](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=6).

## 10) Implementation and experimental setup

- **Implementation:** custom CUDA fused forward and backward kernels; the authors' code is open source. The current repository has evolved, so its present hardware/software requirements are not the 2022 experimental record [official repository](https://github.com/Dao-AILab/flash-attention).
- **Controlled I/O experiment:** one A100; `N=1024`, head dimension 64, 16 heads, batch 64, padding mask, no dropout.
- **BERT-large:** Wikipedia; identical MLPerf initialization; train to 72.0% masked-language-modeling accuracy; 10 runs; eight A100 GPUs.
- **GPT-2:** small and medium on OpenWebText; eight A100 GPUs; Hugging Face and Megatron-LM implementation baselines.
- **LRA:** sequence lengths 1024-4096; accuracy, throughput, and training time under prior benchmark settings.
- **Long documents:** pretrained RoBERTa on MIMIC-III and ECtHR; repeated positional embeddings; contexts up to 16K.
- **Extreme paths:** pretrain on Path-64 and transfer by spatial interpolation of positional embeddings to Path-X/Path-256.
- **Kernel benchmark:** one A100 with 40 GB HBM, dropout and padding mask, exact/approximate/sparse baselines over varying sequence lengths.

All are reported in [Sections 4.1-4.3](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=6).

## 11) Datasets, baselines, and evaluation metrics

| Workload | Baselines | Metrics | What it tests |
| --- | --- | --- | --- |
| BERT-large / Wikipedia | NVIDIA MLPerf 1.1 | minutes to 72.0% MLM accuracy | matched end-to-end target |
| GPT-2 / OpenWebText | Hugging Face, Megatron-LM | perplexity, training days | end-to-end speed at matched quality |
| Long Range Arena | standard Transformer; Linformer, Performer, Reformer, Local, Smyrf | task/average accuracy, speedup | long-sequence quality plus runtime |
| MIMIC-III, ECtHR | contexts from 512 to 16K | micro-F1 | benefit and risk of more context |
| Path-X, Path-256 | prior efficient-attention models | accuracy | feasibility at 16K/64K |
| A100 attention kernels | PyTorch, Megatron, Linformer, OpenAI sparse, others | milliseconds, HBM traffic, GB memory | mechanism-level performance |

Perplexity is lower-is-better language-model uncertainty. Micro-F1 aggregates label decisions globally and is useful for multi-label long-document classification. A speedup ratio is meaningful only with its denominator, hardware, shape, precision, and scope.

## 12) Results and what they actually demonstrate

### Controlled mechanism evidence

For the Figure 2 setting:

| Implementation | GFLOPs | HBM reads/writes | Runtime |
| --- | ---: | ---: | ---: |
| Standard attention | 66.6 | 35.3 GB | 35.1 ms |
| FlashAttention | 75.2 | 4.4 GB | 11.7 ms |

FlashAttention does about 13% more arithmetic but transfers about eight times less HBM data and runs about three times faster. This is the cleanest evidence for the paper's memory-I/O diagnosis [Figure 2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=6).

### End-to-end training

- **BERT-large:** `20.0 +/- 1.5` minutes for NVIDIA MLPerf versus `17.4 +/- 1.4` for FlashAttention. `20/17.4` is about `1.15`, hence the authors' description "15% faster"; elapsed time itself falls about 13% [Table 1](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=7).
- **GPT-2 small:** perplexity 18.2 in 9.5 days (Hugging Face), 4.7 (Megatron-LM), and 2.7 (FlashAttention).
- **GPT-2 medium:** perplexity 14.2 in 21.0, 11.5, and 6.9 days, respectively [Table 2](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=7).

Matched perplexity supports the claim that replacing the implementation does not harm the modeled function in these training runs. The smaller end-to-end speedups than the Figure 1 kernel result remind us that attention is only part of total training.

### Long-sequence benchmarks and quality

- **LRA:** standard Transformer average accuracy 59.3; dense FlashAttention 59.8 at 2.4x speed; block-sparse 59.6 at 2.8x. The paper cautions that LRA accuracy is tuning-sensitive [Table 3](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=7).
- **GPT-2 context:** FlashAttention at 4K context obtains perplexity 17.2 in 3.6 days, while Megatron-LM at 1K obtains 18.2 in 4.7 days [Table 4](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=8).
- **MIMIC-III:** micro-F1 rises from 52.8 at 512 to 57.1 at 16K.
- **ECtHR:** micro-F1 rises from 72.2 at 512 to 80.7 at 8K, then falls to 79.2 at 16K. More context is not monotonically better [Table 5](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=8).
- **Path tasks:** dense FlashAttention reaches 61.4% on Path-X; block-sparse reaches 63.1% on Path-256 [Table 6](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=8).

### Memory and runtime scaling

In the tested A100 benchmark, dense FlashAttention is up to `3x` faster than PyTorch exact attention and up to `20x` more memory-efficient than exact baselines. Its runtime is still quadratic for dense attention; its additional memory grows linearly [Section 4.3](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=9).

### Supported conclusion

The experiments support that reducing HBM traffic can make exact dense attention substantially faster and more memory-efficient on the evaluated GPUs, and that reinvesting saved resources in longer context can improve selected tasks.

### Tempting but unsupported conclusions

They do not show linear-time dense attention, universal speedups, automatic quality gains at fixed context, or superiority over all sequence architectures. The sparse 64K result is not exact dense attention.

## 13) Limitations, failure modes, assumptions, and edge cases

**Authors' explicit limitations:** each attention variant required a low-level CUDA kernel; implementations might not transfer across GPU generations; the formal analysis covered one GPU and not GPU-GPU transfers; broader I/O-aware deep learning remained future work [Section 5](https://proceedings.neurips.cc/paper_files/paper/2022/file/67d57c32e20fd0a7a302cb81d36e40d5-Paper-Conference.pdf#page=9).

**Additional critical analysis:**

- Dense arithmetic remains `O(N^2 d)`, so eventually compute dominates even if memory fits.
- Tile size is constrained by SRAM, registers, occupancy, head dimension, mask, and precision.
- A mathematically exact reordering may differ slightly in finite-precision arithmetic; correctness should be checked within numerical tolerance and by training curves.
- Very short sequences or unsupported shapes may not amortize the fused kernel's overhead.
- Block-sparse attention risks missing important interactions; butterfly sparsity is not universally optimal.
- Most headline measurements use A100 GPUs. CPUs, NPUs, older GPUs, and fog accelerators require new benchmarks.
- Longer-context quality experiments alter the amount of available information and sometimes positional embeddings, so they are not pure kernel ablations.
- ECtHR's 16K decline is an edge case worth remembering: more tokens can add noise or distribution shift.

## 14) Conclusions and practical implications

**Authors' conclusion:** exact attention can be faster and use linear additional memory when its execution is designed around the memory hierarchy. I/O awareness should become a general deep-learning design principle.

**Engineering takeaway:** before replacing dense attention with an approximation, try a verified exact fused kernel and measure the whole application. Record kernel time, peak memory, total step time, communication time, energy, and task quality separately. Preserve a fallback because kernel availability depends on accelerator, software stack, shape, mask, and precision.

**Research takeaway:** algorithmic complexity should include data movement. A paper that reports fewer FLOPs without wall-clock, memory, and hardware details may not have established a practical efficiency improvement.

## 15) Connections to previous papers and how the area is evolving

**P001 - Attention Is All You Need.** Same mathematical self-attention, different execution schedule. FlashAttention does not replace multi-head attention or positional encoding; it implements the attention core more efficiently.

**P002 - FedAvg.** FedAvg reduces the frequency of network communication by doing more local computation. FlashAttention reduces HBM communication by doing recomputation. Both exchange one resource for another, but at different system layers.

**P003 - FedProx.** FedProx addresses statistical and systems heterogeneity across clients. A deployment using FlashAttention can still suffer biased participation, client drift, stragglers, and slow networks. Kernel optimization is not an optimizer or systems-policy substitute.

**Evolution after 2022.** [FlashAttention-2](https://arxiv.org/abs/2307.08691) improves parallelism and work partitioning, reporting around `2x` speed over the first version on its tested A100 settings. [FlashAttention-3](https://arxiv.org/abs/2407.08608) targets Hopper features with asynchronous data movement and FP8 techniques. The area is evolving from one I/O-aware algorithm into hardware-generation-specific co-design.

No prior assessment answers are stored for P001-P003. Today's assessment therefore revisits tensor shapes, exactness, bottleneck diagnosis, and evidence boundaries rather than treating those foundations as mastered.

## 16) Compact glossary

- **HBM:** large off-chip GPU memory.
- **SRAM/shared memory:** small, fast on-chip working memory.
- **Memory bandwidth:** data transferred per second.
- **I/O complexity:** count of transfers between memory levels.
- **Tiling:** process blocks that fit in fast memory.
- **Kernel fusion:** combine operations to avoid intermediate HBM traffic.
- **Online softmax:** incrementally merge stable softmax statistics.
- **Recomputation:** recalculate instead of storing/loading intermediates.
- **Exact attention:** same dense mathematical attention function, within finite-precision tolerance.
- **Block-sparse attention:** skip selected score tiles; usually approximate.
- **Memory-bound:** limited mainly by data movement.
- **Occupancy:** how fully GPU execution resources are kept active.

## 17) Five learning questions of increasing difficulty

> [!success] Formative evaluation recorded
> Mihai's 2026-07-19 answers, corrections, dimension profile, and reassessment plan are stored in [[EV-F-P004-2026-07-19 - FlashAttention Formative Assessment]]. Current evidence supports the core I/O-aware motivation, with targeted revision needed for online-softmax exactness, bottleneck diagnosis, exact-versus-sparse comparison, fallbacks, and controlled ablations.

1. **Recall:** What quadratic tensor does FlashAttention avoid materializing in HBM, and does dense FlashAttention remove quadratic arithmetic?
2. **Mechanism:** Why can recomputing attention tiles during the backward pass be faster than reading previously saved tiles?
3. **Derivation:** Using the running maximum and exponential-sum equations, explain why separately processed score blocks still yield the exact global softmax.
4. **Diagnosis:** Figure 2 reports 75.2 GFLOPs for FlashAttention versus 66.6 for standard attention, yet 11.7 ms versus 35.1 ms. What bottleneck does this diagnose? What measurements would you collect before expecting the same result on a fog GPU?
5. **Critical comparison:** For a 32K-context service, compare standard dense attention, exact FlashAttention, and block-sparse FlashAttention in correctness, memory, latency, implementation risk, and possible quality loss.

## 18) Applied design or reasoning exercise

Design a hierarchical cloud-fog-edge video-event system:

- The cloud trains a Transformer on 16K-token event sequences using eight data-center GPUs.
- Ten fog nodes adapt it on 4K-token local sequences using mixed accelerator models.
- Edge devices run short-window inference and join federated updates.

Specify:

1. where you would use standard attention, exact FlashAttention, or sparse attention, and why;
2. kernel-level metrics (`ms`, HBM traffic, peak memory), model-level metrics (step latency, quality), node-level metrics (energy/temperature), and network-level metrics (bytes and waiting time);
3. a fallback for unsupported devices;
4. numerical and task-level acceptance tests for the exact kernel;
5. an ablation that separates attention-kernel gains from distributed-communication gains; and
6. how hardware-correlated client availability could bias the federated model even if FlashAttention accelerates some clients.

## 19) Self-assessment rubric and answer-before-feedback prompt

Score each dimension from 0 to 4, for a maximum of 20:

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | terms confused | recalls HBM/SRAM | defines them | connects hierarchy to runtime | predicts workload/hardware effects |
| Mechanism | cannot trace | says "tiling" | traces tile flow | explains online softmax | derives merge and backward tradeoff |
| Evidence | repeats headline | cites one number | separates kernel/model metrics | interprets controls | identifies missing evidence |
| Critical analysis | assumes universal win | names one caveat | exact vs sparse clear | maps failure modes | proposes mitigations/tests |
| Applied reasoning | incomplete | generic placement | workable design | justified metrics/fallback | clean multi-level ablation |

Interpretation: `0-5` revisit prerequisites; `6-10` partial understanding; `11-15` operational understanding with gaps; `16-18` strong; `19-20` research-ready explanation.

> Answer the five questions and the applied exercise in your own words before requesting feedback. Mark which statements are supported by the paper and which are deployment assumptions. I will evaluate the response, correct misconceptions, explain weak points, and update the vault afterward.
