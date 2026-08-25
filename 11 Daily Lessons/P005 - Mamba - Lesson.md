---
type: daily-lesson
paper: "[[P005 - Mamba]]"
date: 2026-07-18
daily_slot: 2
assessment_status: pending
---

# Daily ML Paper Learning - Mamba

## 1) Paper identification and why it matters

**Paper:** *Mamba: Linear-Time Sequence Modeling with Selective State Spaces*

**Authors:** Albert Gu and Tri Dao

**Venue/year:** Conference on Language Modeling (COLM), 2024; first posted to arXiv in December 2023

**Primary sources:** [COLM paper PDF](https://openreview.net/pdf?id=tEYskw1VY2), [arXiv:2312.00752](https://arxiv.org/abs/2312.00752), [accessible arXiv HTML](https://arxiv.org/html/2312.00752), and [official implementation/checkpoints](https://github.com/state-spaces/mamba).

Mamba asks whether a sequence model can retain content-dependent reasoning without retaining every past token in an attention KV cache. Its answer is a **selective state space model**: a recurrent model whose update parameters depend on the current token, so the model can choose what to remember, ignore, or expose. A hardware-aware parallel scan then makes that recurrence practical on GPUs. The resulting architecture has linear training work in sequence length and fixed-size recurrent state during autoregressive inference [Sections 1 and 3](https://arxiv.org/html/2312.00752#S1).

Why this is today’s second paper: [[P001 - Attention Is All You Need]] introduced direct token-to-token routing; [[P004 - FlashAttention]] preserved that exact operation while reducing GPU memory traffic. Mamba changes the model class itself. It is therefore the next conceptual fork: **make quadratic attention execute better, or replace it with selective recurrent compression?**

### Learning objectives

By the end, you should be able to:

1. derive a discretized state-space recurrence and distinguish LTI from input-dependent dynamics;
2. explain why selectivity helps with irregularly spaced, content-dependent information;
3. show how affine recurrence steps compose associatively into a parallel scan;
4. trace the Mamba block and its GPU memory flow;
5. interpret the language, DNA, audio, ablation, and efficiency evidence without overgeneralizing it; and
6. decide where Mamba, a Transformer with FlashAttention, or a hybrid is the safer infrastructure choice.

## 2) Prerequisites and key concepts

**Recurrent state.** A recurrent model summarizes prior inputs in a state `h_t`. It does not retain direct random access to every old token; its effectiveness depends on what the state preserves.

**State space model (SSM).** A continuous linear system maps input `x(t)` through latent state `h(t)` to output `y(t)`:

$$
h'(t)=Ah(t)+Bx(t),\qquad y(t)=Ch(t).
$$

After discretization, it becomes a recurrence over tokens or samples.

**Linear time invariance (LTI).** “Linear” describes the state update for fixed parameters; “time-invariant” means the same `A,B,C` and step size are used at every position. An LTI recurrence can be represented as one fixed convolution, which enables highly parallel training.

**Selectivity.** Mamba makes important SSM parameters functions of the input. Dynamics are now time-varying: a token can open or close a memory-like gate.

**Discretization.** A rule such as zero-order hold converts the continuous system into discrete parameters `A_bar,B_bar` for a learned step size `Delta`.

**Parallel scan.** A prefix-scan algorithm evaluates an associative recurrence composition in a tree-like schedule. It lowers the parallel dependency depth for training even though the model is recurrent.

**HBM and SRAM.** GPU HBM is large but relatively slow; on-chip SRAM/registers are small and fast. Mamba’s fused scan keeps expanded states on-chip and avoids writing the full `B x L x D x N` state tensor to HBM [Section 3.3](https://arxiv.org/html/2312.00752#S3.SS3).

**KV cache.** A causal Transformer stores previous keys and values for decoding. This memory grows with context length. Mamba instead carries a fixed-size state per layer; total generation is still sequential, but stored context does not grow token by token.

**Perplexity.** Exponentiated average negative log-likelihood; lower is better. It is meaningful only under comparable data, tokenizer, token count, and evaluation procedure.

### 2.1 Concept-by-concept intuition with examples

Read this before the formal equations if the notation feels dense.

#### Recurrent state: a fixed-size notebook

Imagine reading: `The alarm was triggered by pump 7 ... 2,000 routine events ... investigate the pump.` Attention can revisit stored representations of earlier tokens. A recurrent model carries a notebook `h_t`; it must write “pump 7” and protect it while routine events pass. The state is not the whole past but a learned summary. Different histories may map to the same state when their differences no longer matter.

#### State dimension `N`: several memory slots per channel

A scalar recurrence has one memory value. An SSM gives each channel `N` state values. One component might react quickly to a vibration spike, another preserve a slow temperature trend, and another track periodic behavior. These roles are learned.

Example: with `D=64` channels and `N=16`, one layer carries `64*16=1,024` recurrent values per sequence. It stays 1,024 whether the context has 100 or 100,000 tokens.

#### State transition `A`: how old memory evolves

Think of `A` as the state’s behavior before new input is written. A fast-decaying component acts like short-term memory; a slow-decaying component preserves longer trends.

Scalar example: `h_t=0.9h_(t-1)` turns 1 into `0.9, 0.81, 0.729, ...`. With multiplier `0.999`, the memory survives much longer. Mamba uses structured, stable dynamics rather than a new unrestricted dense RNN matrix at every token.

#### Input map `B`: what gets written

`B` transforms the input into a state update. A pressure spike might be written strongly into a fast anomaly state, while a routine heartbeat contributes almost nothing. In Mamba, `B_t` depends on the current token, so different inputs can write different information.

#### Output map `C`: what gets read

The state may remember more than the current output needs. `C` selects what is exposed. A state might preserve identity and location; “where?” should expose location-related information, while “who?” should expose identity-related information. This is intuition—learned coordinates need not have human-readable labels.

#### Step size `Delta`: how strongly memory advances

Discretization describes how much continuous evolution occurs between samples. Cooling for one second changes temperature less than cooling for one hour. Mamba learns `Delta_t` from each input: an important boundary can cause a large state change, while filler can cause a small change. Think “how strongly should memory advance now?”, not literal clock time.

#### Discretization: converting flow into token updates

A differential equation is continuous, but tokens and sensor samples are discrete. Discretization converts `A,B,Delta` into `A_bar,B_bar` so the model can compute:

`new state = evolved old state + written input`.

Analogy: moving at 2 m/s gives 2 m displacement over one second and 0.2 m over 0.1 seconds. The underlying law is unchanged; the discrete update depends on the step.

#### LTI: the same filter at every position

A fixed exponential average, `h_t=0.9h_(t-1)+0.1x_t`, treats “critical fault” and “routine heartbeat” with the same rule. It can model regular patterns but cannot decide from content that one item deserves more memory. Because its parameters are fixed, an LTI SSM can be expanded into one convolution and trained efficiently.

#### Selectivity: a content-dependent memory policy

A simplified selective recurrence might use `g=0.95` for “fault at pump 7” and `g=0.01` for routine telemetry. The alarm is written strongly; filler barely changes memory. Mamba implements a richer vector version using input-dependent `Delta_t,B_t,C_t`.

“State space” supplies structured memory. “Selective” makes its write, preserve, and read behavior depend on content.

#### Fixed convolution versus selective recurrence

Suppose an important alarm appears sometimes 3 positions back and sometimes 3,000 positions back. A fixed convolution primarily learns a position-based filter. A selective recurrence can recognize the alarm when it arrives and preserve it regardless of distance. Input-dependent dynamics remove the single fixed-convolution path, motivating selective scan.

#### Parallel scan: combine transitions in a tree

For `h_1=a_1h_0+b_1` and `h_2=a_2h_1+b_2`, substitution gives:

`h_2=(a_2a_1)h_0+(a_2b_1+b_2)`.

Two steps become one pair `(a_2a_1, a_2b_1+b_2)`. These pairs compose associatively, so a GPU can combine neighboring ranges in a tree. With eight tokens, ranges grow from 1 to 2 to 4 to 8. Scan does not make tokens independent; it reorganizes the dependent recurrence for parallel hardware.

#### Selective scan versus attention

Attention asks: “Which stored earlier representations should this token directly read?” It retains addressable history.

Selective scan asks: “How should this token transform the running state, and what should be read from that compressed state?” It lacks direct random access to every old token. This is why Mamba is a different model, not a faster attention kernel.

#### HBM, SRAM, fusion, and recomputation

A naïve implementation could materialize `B*L*D*N` state values. With `B=8,L=4096,D=1024,N=16`, that exceeds 536 million values—over 1 GiB at two bytes each. The fused scan keeps chunks and partial state on-chip, writes compact outputs, and recomputes some backward intermediates rather than reload a giant HBM tensor.

The systems principle resembles FlashAttention—arithmetic can be cheaper than HBM traffic—but the mathematical algorithms differ.

#### Short convolution: detect local motifs

The short 1D convolution detects nearby patterns such as “rise-rise-spike,” a word fragment, or an audio onset. The selective SSM carries information across long distances. The short convolution is not the long-term memory.

#### Gate branch and residual connection

The main branch applies convolution and selective state processing. A second activated branch multiplicatively controls how much processed signal passes. Think: the SSM prepares a candidate message; the gate controls its volume.

The residual path computes `output=input+learned update`, so the block can preserve information without rebuilding everything. Residual connections are common deep-learning infrastructure, not unique to Mamba.

#### Linear scaling and fixed recurrent memory

For fixed width and state size, doubling sequence length roughly doubles Mamba’s sequence work rather than quadrupling an `L x L` attention matrix. This does not mean instantaneous generation or unlimited memory. Autoregressive output is still sequential, and finite state can forget.

At inference, a Transformer KV cache resembles shelves that retain every book for later retrieval. Mamba resembles a fixed-size research notebook that continuously summarizes books. Shelves grow but support direct retrieval; the notebook stays compact but must choose what to preserve.

#### Perplexity is not general intelligence

Perplexity measures predictive uncertainty under a particular dataset and tokenizer. It does not directly measure truth, reasoning, latency, safety, or long-context retrieval. A lower comparable perplexity supports better next-token prediction, not every broader claim.


## 3) Historical and technical context

Classical state-space methods long predate deep learning. Structured neural SSMs such as [S4](https://arxiv.org/abs/2111.00396) learned long-range sequence transformations by giving the state matrix special structure and exploiting recurrence/convolution equivalence. They became strong on continuous signals and Long Range Arena, but their language results remained behind modern Transformers.

Several pre-Mamba alternatives explored subquadratic sequence modeling:

- [linear attention](https://arxiv.org/abs/2006.16236) rewrote an attention approximation as a recurrence;
- [H3](https://arxiv.org/abs/2212.14052) inserted structured SSMs into a gated architecture;
- [Hyena](https://arxiv.org/abs/2302.10866) used data-controlled gating around long implicit convolutions;
- [RetNet](https://arxiv.org/abs/2307.08621) connected parallel, recurrent, and chunkwise representations; and
- [RWKV](https://arxiv.org/abs/2305.13048) developed a recurrent language model related to linear attention.

The authors’ diagnosis is that efficient LTI models cannot change how information propagates based on token content. Static convolutions can learn *where in time* to look when spacing is regular, but not *which encountered items* deserve memory when spacing and relevance vary. Attention avoids this compression by retaining and comparing previous representations, but pays quadratic training cost and a growing inference cache [Sections 1-3.1](https://arxiv.org/html/2312.00752#S3.SS1).

Mamba’s historical contribution is to join three ideas that had usually been separated: structured dynamical-system state, input-dependent gating, and GPU-aware scan implementation.

## 4) Problem addressed

The paper frames sequence modeling as **selective compression of context**.

- Attention is effective partly because it performs little compression: each new token can directly access earlier keys and values.
- Recurrent models are efficient because they compress history into a finite state.
- A non-selective recurrent model can be efficient but preserve the wrong information.

The formal challenge is to replace fixed dynamics

$$
h_t=\bar A h_{t-1}+\bar Bx_t
$$

with content-dependent dynamics

$$
h_t=\bar A_t h_{t-1}+\bar B_t x_t,
$$

without losing practical GPU efficiency. Once parameters depend on `x_t`, one fixed global convolution no longer represents the layer; naïvely materializing every expanded state is too memory-intensive.

## 5) Challenges identified

1. **Content-dependent memory:** the model must keep rare relevant tokens and ignore arbitrary fillers.
2. **Loss of convolution equivalence:** time-varying parameters prevent the fast fixed-convolution path used by prior SSMs.
3. **Sequential recurrence:** ordinary evaluation has a token-by-token dependency chain that underuses training hardware.
4. **Expanded-state memory:** a naïve `B x L x D x N` state tensor is much larger than the input/output.
5. **Stable long-range dynamics:** learned discretization and state transitions must avoid destroying useful memory.
6. **General architecture design:** a better SSM layer still needs a competitive residual network around it.
7. **Evidence across modalities:** success on a synthetic recall task alone would not establish a general foundation-model backbone.

## 6) Related literature and what gap remained

Prior structured SSMs supplied long-memory mathematical structure and recurrent/convolutional duality. Gated architectures supplied input-dependent nonlinear interactions. Efficient Transformer work such as [[P004 - FlashAttention]] supplied hardware-aware fusion and recomputation. Yet a gap remained:

- H3 and Hyena gates did not make the sequence-axis state transition itself selective;
- LTI SSMs could not condition propagation on the current token;
- naïve selective recurrence lost the convolutional training path; and
- no attention-free architecture had yet matched a strong modern Transformer recipe across language scaling while also presenting evidence on million-length real sequences.

Mamba’s claimed gap closure is therefore not simply “an RNN that is linear.” It is an **input-dependent structured recurrence plus a fused scan plus a simplified block**, evaluated across discrete and continuous modalities [Sections 3 and 4](https://arxiv.org/html/2312.00752#S3).

## 7) Proposed solution

Mamba has three coordinated contributions.

### A. Selective SSM (called S6 in parts of the paper)

Compute `Delta_t`, `B_t`, and `C_t` from the current input. `Delta_t` controls how strongly state moves toward the current input versus preserving its past; `B_t` controls what enters state; `C_t` controls what state content becomes output.

### B. Hardware-aware selective scan

Evaluate the recurrence using:

- a work-efficient parallel prefix scan;
- kernel fusion so discretization, update, and output formation occur on-chip; and
- recomputation of intermediate states in the backward pass instead of storing them in HBM.

### C. Homogeneous Mamba block

Combine the H3-style sequence path with a gated-MLP-style branch into one repeated block. The architecture is fully recurrent and contains no attention layer and no separate conventional MLP block [Figure 3 and Section 3.4](https://arxiv.org/html/2312.00752#S3.SS4).

**Authors’ claim:** these choices produce Transformer-quality sequence modeling with linear sequence scaling and high inference throughput. **Tutor interpretation:** the paper provides strong small-to-medium-scale evidence for that claim, but not proof that every Transformer affordance or frontier-scale regime transfers.

## 8) Architecture and system design

![[99 Assets/Diagrams/P005/P005-fig01-original-architecture.png]]

**Provenance:** cropped original Figure 3, rendered and visually verified from the [paper PDF, page 8](https://arxiv.org/pdf/2312.00752#page=8).

Read the figure left to right:

1. **H3 path:** local convolution and SSM perform sequence transformation, surrounded by multiplicative projections.
2. **Gated MLP:** one projected branch is transformed and multiplied by a second activated branch.
3. **Mamba:** keep the two-branch gated pattern, put a short convolution and selective SSM in the main branch, and use SiLU/Swish activations.

The paper expands model width internally by factor `E`; all reported experiments fix `E=2`. Most parameters are in input/output linear projections, while the inner SSM is comparatively small. Two Mamba blocks are used to match the parameter budget of a Transformer’s attention-plus-MLP pair. Blocks are interleaved with standard normalization and residual connections; an optional normalization is used at the location described by the authors [Section 3.4](https://arxiv.org/html/2312.00752#S3.SS4).

### System dataflow

For an input batch shaped `B x L x D` and state dimension `N`:

1. project input into the block’s main and gate branches;
2. apply the short convolution and activation on the main branch;
3. derive token-dependent SSM parameters;
4. load compact parameters from HBM into on-chip memory;
5. discretize and scan without storing all `B x L x D x N` states in HBM;
6. write `B x L x D` outputs;
7. multiply by the activated gate branch and project back to model width.

The method is causal and recurrent. The original paper does not design a bidirectional encoder, cluster collective algorithm, federated protocol, privacy mechanism, or fault-tolerant serving layer.

## 9) Algorithms, equations, or mechanisms

### 9.1 From continuous dynamics to a recurrence

Start with

$$
h'(t)=Ah(t)+Bx(t),\qquad y(t)=Ch(t).
$$

With zero-order hold over step size `Delta`, the discretized parameters are

$$
\bar A=\exp(\Delta A),
$$

$$
\bar B=(\Delta A)^{-1}\left(\exp(\Delta A)-I\right)\Delta B,
$$

giving

$$
h_t=\bar A h_{t-1}+\bar Bx_t,\qquad y_t=Ch_t.
$$

For an LTI SSM, these parameters are fixed across `t`; expanding the recurrence yields a fixed convolution kernel. Mamba instead computes schematically

$$
B_t=s_B(x_t),\qquad C_t=s_C(x_t),\qquad
\Delta_t=\operatorname{softplus}(\theta_\Delta+s_\Delta(x_t)),
$$

then discretizes at every step. The exact projections and broadcasting are given in Algorithms 1-2 and Section 3.2 of the [paper](https://arxiv.org/html/2312.00752#S3.SS2).

### 9.2 Intuition for `Delta`, `B`, and `C`

- A **large `Delta_t`** strongly updates/resets toward the current input.
- A **small `Delta_t`** preserves old state and makes the current item transient.
- `B_t` controls which input features are written.
- `C_t` controls which state features are read into the output.

The paper’s ablations identify `Delta` as the single most important selective parameter, while selecting all three works best [Figure 13](https://arxiv.org/html/2312.00752#S4.SS6.SSS2).

### 9.3 Connection to an ordinary gate

For the scalar special case in the paper, the selective SSM becomes

$$
g_t=\sigma(\operatorname{Linear}(x_t)),
$$

$$
h_t=(1-g_t)h_{t-1}+g_tx_t.
$$

This shows that learned recurrent gating is not merely an analogy; it can arise from SSM discretization [Theorem 1](https://arxiv.org/html/2312.00752#S3.SS5.SSS1).

**Worked example.** Suppose the current memory is `h_(t-1)=0.8`.

- For a relevant input `x_t=1.0`, let `g_t=0.9`: `h_t=0.1*0.8+0.9*1.0=0.98`.
- For an irrelevant filler `x_t=0.2`, let `g_t=0.02`: `h_t=0.98*0.8+0.02*0.2=0.788`.

The relevant item nearly replaces memory; the filler barely perturbs it. This numerical example is an intuition aid, not a reported experiment.

### 9.4 Why the recurrence can be parallel-scanned

Write each scalar affine update as a pair `(a_t,b_t)`:

$$
h_t=a_th_{t-1}+b_t.
$$

Two consecutive updates compose as

$$
(a_2,b_2)\circ(a_1,b_1)=(a_2a_1,\;a_2b_1+b_2).
$$

This composition is associative. Therefore a prefix scan can combine neighboring transformations in a tree and recover every prefix transformation in logarithmic parallel depth. The recurrence remains causal; the algorithm only changes how known training inputs are scheduled.

### 9.5 Why not materialize the expanded state?

An illustrative tensor with `B=8`, `L=65,536`, `D=1,024`, `N=16` contains

$$
8\cdot65{,}536\cdot1{,}024\cdot16=8{,}589{,}934{,}592
$$

state elements, or `16 GiB` at two bytes each, before gradients and other activations. Selective scan keeps chunks of that expansion in SRAM/registers, writes only outputs, and recomputes intermediate states during backward [Section 3.3](https://arxiv.org/html/2312.00752#S3.SS3).

### 9.6 Complexity and inference nuance

The selective recurrence has linear work in sequence length `L`, commonly summarized as `O(BLDN)` for fixed state size `N`; attention has `O(BL^2D)` pairwise interaction work. At autoregressive inference, Mamba’s stored recurrent state is constant with respect to context length and each layer performs a fixed-size update per new token. **This does not mean constant total generation time:** generating `T` tokens still requires `T` sequential steps.

### 9.7 End-to-end selective-memory walkthrough

Consider:

`[normal, ALARM:pump7, normal, normal, QUERY:which-pump?]`.

Use the scalar gate recurrence only as intuition:

`h_t=(1-g_t)h_(t-1)+g_tx_t`.

1. Normal value 0 with `g=0.02` leaves state near zero.
2. Encode pump 7 as value 7 with `g=0.95`; state becomes about 6.65.
3. Filler value 0 with `g=0.01` leaves about 6.58.
4. Another filler leaves about 6.52.
5. At the query, an input-dependent read map `C_t` exposes the relevant state so the output head can predict pump 7.

A fixed moving average with the same gate at every step would write the alarm less decisively and repeatedly decay it. Selectivity makes semantic importance different from token distance.

Real Mamba is vector-valued and includes structured `A_bar_t,B_bar_t,C_t`, projections, a local convolution, SiLU gates, normalization, residual connections, and an output projection. The scalar story explains the memory decision, not the exact tensor implementation.


## 10) Implementation and experimental setup

- **Code path:** the authors implement a fused CUDA selective-scan kernel and release code/checkpoints in the [official repository](https://github.com/state-spaces/mamba). The maintained repository has evolved, so present defaults should not be treated as the complete 2023/2024 experiment specification.
- **Architecture:** experiments fix inner expansion `E=2`, use SiLU/Swish, and primarily use real-valued SSM parameters except for the long-context audio experiment [Sections 3.4, 3.6, and 4.4](https://arxiv.org/html/2312.00752#S3.SS4).
- **Synthetic induction:** 2-layer models train at sequence length 256 with vocabulary size 16; Mamba uses model dimension 64 while comparison models use 128; testing extends up to `2^20=1,048,576` tokens [Section 4.1.2 and paper page 10](https://arxiv.org/pdf/2312.00752#page=10).
- **Language:** decoder-only models mirror GPT-3 size configurations, use the Pile and GPT-NeoX tokenizer, and compare sizes from 130M through 2.8B. The released models and comparison table use 300B-token training for the main Mamba/Pythia/RWKV comparison; context is 2048 for Mamba and Pythia and 1024 for RWKV [official repository](https://github.com/state-spaces/mamba) and [Section 4.2](https://arxiv.org/html/2312.00752#S4.SS2).
- **DNA model-size scaling:** HG38; sequence length 1024; global batch 1024 (`1,048,576` tokens per batch); 10,000 steps, totaling about 10B tokens.
- **DNA context scaling:** roughly 1.3M-1.4M parameter models, fixed tokens per batch and total training tokens, sequence lengths up to about one million [Section 4.3](https://arxiv.org/html/2312.00752#S4.SS3).
- **Audio:** YouTubeMix piano at 16 kHz for long-context next-sample prediction; SC09 one-second spoken-digit clips for unconditional autoregressive generation [Section 4.4](https://arxiv.org/html/2312.00752#S4.SS4).
- **Efficiency:** A100 scan and inference benchmarks compare the fused scan with PyTorch scan and FlashAttention-2 and compare end-to-end generation throughput with similar-size Transformers [Section 4.5](https://arxiv.org/html/2312.00752#S4.SS5).

## 11) Datasets, baselines, and evaluation metrics

| Setting | Data / task | Main baselines | Metrics |
| --- | --- | --- | --- |
| Synthetic selection | selective copying; induction heads | S4, H3, Hyena, attention with positional variants | accuracy; length extrapolation |
| Language pretraining | the Pile | GPT-style Transformer, Transformer++, H3, Hyena, RWKV | validation perplexity; scaling curve |
| Language zero-shot | LAMBADA, HellaSwag, PIQA, ARC-Easy, ARC-Challenge, WinoGrande | Pythia, RWKV, GPT-Neo/J, OPT, H3 | perplexity, accuracy, paper’s average accuracy |
| Genomics | HG38; five-great-apes classification | Transformer++, HyenaDNA | perplexity; classification accuracy |
| Long audio | YouTubeMix | SaShiMi (S4+MLP) | bits per byte / NLL |
| Speech generation | SC09 | SampleRNN, WaveNet, WaveGAN, DiffWave, SaShiMi | NLL, FID, inception score, modified IS, AM score |
| Systems | A100 scan and generation | PyTorch scan, FlashAttention-2, Transformer | scan time, memory, tokens/s throughput |

**Metric cautions:** lower perplexity or bits per byte is better. Lower FID indicates generated-sample features closer to real data, but no single automated audio metric proves perceptual quality. Zero-shot “average” mixes distinct tasks. Throughput depends on batch size, sequence length, precision, hardware, and implementation.

## 12) Results and what they actually demonstrate

### 12.1 Synthetic evidence for selectivity

On selective copying, the paper reports:

| Architecture / inner layer | Accuracy (%) |
| --- | ---: |
| S4, no gate | 18.3 |
| S6, no gate | 97.0 |
| H3 + S4 | 57.0 |
| H3 + Hyena | 30.1 |
| H3 + S6 | 99.7 |
| Mamba + S4 | 56.4 |
| Mamba + Hyena | 28.4 |
| Mamba + S6 | 99.8 |

Changing the inner layer from LTI S4 to selective S6 is far more important here than changing the surrounding gate architecture. On induction, Mamba solves the task and extrapolates from length 256 to one-million-token tests in the authors’ setup [Figures 4-5](https://arxiv.org/html/2312.00752#S4.SS1).

**What this demonstrates:** token-dependent recurrence solves these controlled selection mechanisms. **What it does not:** synthetic associative recall is not full natural-language in-context learning.

### 12.2 Language modeling

Selected values from the paper’s zero-shot table:

| Model | Params | Pile ppl ↓ | LAMBADA acc ↑ | HellaSwag ↑ | Paper avg ↑ |
| --- | ---: | ---: | ---: | ---: | ---: |
| Pythia | 160M | 29.64 | 33.0 | 30.2 | 40.6 |
| Mamba | 130M | 10.56 | 44.3 | 35.3 | 44.7 |
| Pythia | 1.0B | 7.82 | 56.1 | 47.2 | 51.9 |
| Mamba | 790M | 7.33 | 62.7 | 55.1 | 57.1 |
| Pythia | 2.8B | 6.73 | 64.7 | 59.3 | 59.1 |
| Mamba | 2.8B | 6.22 | 69.2 | 66.1 | 63.3 |
| Pythia | 6.9B | 6.51 | 67.1 | 64.0 | 61.7 |

The Mamba-2.8B row also reports PIQA 75.2, ARC-Easy 69.7, ARC-Challenge 36.3, and WinoGrande 63.5. The controlled scaling-law study reports that Mamba matches the strong Transformer++ recipe through the tested range, and the 2.8B downstream average exceeds Pythia-6.9B [Section 4.2 and Table 1](https://arxiv.org/html/2312.00752#S4.SS2).

**Strongest comparison:** Mamba versus Pythia/RWKV under the same Pile/NeoX-tokenizer/300B-token regime. **Weaker comparison:** GPT-J/OPT and other table entries use different tokenizers or training recipes. The results support competitiveness at these sizes; they do not establish dominance over later frontier Transformers.

### 12.3 DNA and audio

- On HG38 model-size scaling, the largest Mamba configuration (about 40M parameters) matches Transformer++ and HyenaDNA curves using roughly 3-4x fewer parameters, according to the authors’ scaling plot.
- At fixed small model size and controlled token budget, Mamba perplexity improves as DNA context grows to about 1M, while HyenaDNA worsens [Figure 7](https://arxiv.org/html/2312.00752#S4.SS3).
- On YouTubeMix, both Mamba and SaShiMi improve with longer context, but Mamba is better throughout and the gap widens [Section 4.4.1](https://arxiv.org/html/2312.00752#S4.SS4.SSS1).
- On SC09, the 6.1M Mamba reports FID `0.94` versus SaShiMi `1.99`; the 24.3M Mamba reports `0.67`. This supports the authors’ “more than half” FID-reduction claim in that benchmark [Figure 10](https://arxiv.org/html/2312.00752#S4.SS4.SSS2).

The “real data up to million length” claim is supported by DNA/audio experiments. It should not be restated as a million-token natural-language result.

### 12.4 Efficiency

- The fused scan is reported as 20-40x faster than a standard PyTorch scan in the authors’ scan benchmark.
- It becomes faster than FlashAttention-2 beyond sequence length 2K for the tested A100 scan shape.
- End-to-end Mamba inference reaches 4-5x the throughput of similar-size Transformers in the tested settings because the absent KV cache permits much larger batches [Figure 12](https://arxiv.org/html/2312.00752#S4.SS5).

These are **context-specific measured crossovers**, not universal claims that every Mamba layer is faster than attention after 2K tokens. Different state size, head dimension, precision, batch, accelerator, kernel, and memory budget can move the crossover.

### 12.5 Ablations

When none of `Delta,B,C` are selective, perplexity is `10.93`; `B` alone gives `10.15`, `C` alone `9.98`, `Delta` alone `9.81`, and all three `8.71`. Increasing state dimension improves perplexity by more than 1.0 at about 1% extra parameters only when `B` and `C` are selective [Figures 13 and 16](https://arxiv.org/html/2312.00752#S4.SS6.SSS2).

**Supported conclusion:** selectivity, especially learned `Delta`, is the main causal modeling contribution; larger state becomes useful when the model can choose what enters and leaves it.

### Tempting conclusions the evidence does not support

- Mamba does not prove attention is obsolete.
- Linear asymptotic complexity does not guarantee lower latency at every sequence length.
- Fixed recurrent state is not lossless storage or direct random access.
- Million-length DNA/audio/synthetic results are not million-token language results.
- Base-model pretraining results do not establish instruction following, tool use, RLHF behavior, or retrieval quality in every regime.

## 13) Limitations, failure modes, assumptions, and edge cases

### Authors’ explicit limitations

- **Continuous-discrete no-free-lunch:** selectivity helps discrete information-dense data but can impede modalities where LTI SSM inductive bias is strong.
- **Downstream affordances remain open:** fine-tuning, prompting, in-context learning, instruction tuning, RLHF, and quantization were not established comprehensively.
- **Scale is limited:** experiments stop below the size of strong 7B-plus open models; larger-scale quality and engineering remain open [Discussion](https://arxiv.org/html/2312.00752#S5).

### Additional critical analysis

- **Finite-state bottleneck:** multiple histories can map to similar states; exact retrieval of an arbitrary old token is not guaranteed.
- **No explicit pairwise map:** attention exposes token-to-token weights; Mamba’s compressed state is harder to inspect and may be less suitable when direct routing is central.
- **Hardware portability:** practical gains rely on optimized scan kernels. CPUs, NPUs, older GPUs, and edge accelerators need independent measurement.
- **Short-context crossover:** kernel overhead and strong attention kernels can make Transformers faster at short lengths.
- **Sequential decoding remains:** constant memory and fixed per-token work do not remove the serial dependency between generated tokens.
- **Packed boundaries:** the state must learn or receive a correct reset signal; otherwise information can bleed between independent sequences.
- **Causal orientation:** the paper’s language model is unidirectional. Bidirectional representation learning requires a modified design and new evidence.
- **Benchmark scope:** language results top out around 3B and 300B training tokens; “Transformer-quality” is bounded by those recipes and dates.
- **Distributed omissions:** the paper does not evaluate tensor/pipeline parallel communication, federated client drift, intermittent devices, privacy, fault tolerance, or energy on fog/edge nodes.
- **Numerical behavior:** long recurrent products and mixed precision can have stability constraints even when the parameterization is designed carefully.

## 14) Conclusions and practical implications

**Authors’ conclusion:** input-dependent selection lets structured SSMs perform context-dependent reasoning while preserving linear sequence scaling; Mamba is a plausible general sequence-model backbone.

**Practical implication:** Mamba is especially attractive when sequences are long, KV-cache memory limits batch size, and the deployment has an efficient selective-scan kernel. A Transformer with [[FlashAttention]] remains attractive when direct retrieval, mature tooling, broad hardware support, or compatibility with a pretrained Transformer ecosystem matters more.

**Evaluation rule:** compare end-to-end systems, not asymptotic labels. Record task quality, prefill latency, decode latency, tokens/s at fixed latency targets, peak memory, energy, batch size, context length, and fallback behavior on every device class.

## 15) Connections to previous papers and how the area is evolving

**P001 — Attention Is All You Need.** A Transformer keeps direct token-to-token routing. Mamba compresses history into state. The central tradeoff is random access versus selective fixed-size memory.

**P004 — FlashAttention.** FlashAttention changes the execution algorithm but preserves exact dense attention and quadratic arithmetic. Mamba changes the sequence operator and obtains linear sequence work. Both use fusion, on-chip memory, and recomputation; they optimize different algorithmic objects.

**P002 — FedAvg.** FedAvg performs more client-local computation to reduce network rounds. Mamba/FlashAttention perform or recompute work to reduce memory/caching costs. The common design lesson is to trade abundant computation for scarce communication or memory—but the bottlenecks occur at different layers.

**P003 — FedProx.** Faster local sequence models do not fix non-IID client drift, partial participation, or biased availability. In fact, hardware-dependent Mamba support could correlate participation with device class and create a new systems/statistical bias.

**Research evolution.** [Mamba-2](https://arxiv.org/abs/2405.21060), published at ICML 2024, develops state-space duality between SSMs and structured attention and reports a core layer 2-8x faster than Mamba’s original selective SSM. The recent [Mamba-3](https://arxiv.org/abs/2603.15569) shifts toward inference-first design with richer recurrences, complex state updates, and a multi-input/multi-output formulation. The area is moving away from a simple “attention versus recurrence” binary toward a shared algebra of structured sequence operators and hardware-aware hybrids.

No assessment answers for P001-P004 are recorded in the vault yet. This lesson therefore deliberately revisits recurrence, tensor shapes, memory hierarchy, evidence boundaries, and the difference between kernel and end-to-end claims.

## 16) Compact glossary

- **SSM:** state space model; a latent-state dynamical sequence model.
- **Structured SSM:** an SSM whose matrices are constrained for efficient computation.
- **LTI:** linear time-invariant; fixed dynamics at every sequence position.
- **Discretization:** convert continuous dynamics into token/sample-step updates.
- **`Delta`:** learned effective step size; in Mamba, a major selection control.
- **Selective SSM / S6:** input-dependent SSM evaluated by a scan.
- **Scan:** parallel computation of all prefix recurrence compositions.
- **State dimension `N`:** latent capacity per input channel.
- **Expansion factor `E`:** inner block width relative to model width; paper uses `E=2`.
- **KV cache:** stored Transformer keys/values from prior decoding steps.
- **HBM:** large off-chip accelerator memory.
- **SRAM:** small, fast on-chip memory.
- **Recomputation:** recalculate intermediates in backward instead of storing them.
- **Perplexity:** exponentiated average predictive loss; lower is better.
- **FID:** distributional distance used for generated samples; lower is better.

## 17) Five learning questions of increasing difficulty

1. **Recall:** What information does a causal Transformer keep during decoding, and what does Mamba keep instead?
2. **Mechanism:** Why can a fixed LTI convolution solve ordinary copying yet fail selective copying with randomly placed relevant tokens?
3. **Derivation:** Given affine updates `(a_1,b_1)`, `(a_2,b_2)`, and `(a_3,b_3)`, derive their composition and explain why associativity permits a parallel prefix scan.
4. **Evidence:** Which experiments most directly show that *selectivity*, rather than only the surrounding Mamba block, causes the quality improvement? What alternative explanation remains?
5. **Critical design:** For a 64K-context service, compare Mamba and a Transformer with FlashAttention in memory growth, prefill/decode work, exact retrieval, throughput, kernel maturity, and failure modes. Under what workload could the asymptotically better model still lose?

## 18) Applied design or reasoning exercise

Design a cloud-fog-edge model for an intelligent transport network:

- 20,000 edge sensors emit event tokens continuously;
- fog nodes must detect anomalies from the last 100,000 events within 100 ms;
- the cloud performs weekly training and supports forensic queries that may require retrieving one exact historical event;
- fog hardware includes recent NVIDIA GPUs, older GPUs, and NPUs; and
- model updates use federated learning across municipalities with non-IID traffic patterns.

Produce a one-page design that specifies:

1. where to use Mamba, a FlashAttention Transformer, or a hybrid;
2. how state is reset at device, trip, and municipality boundaries;
3. the exact-retrieval fallback when a fixed recurrent state is insufficient;
4. per-device capability detection and a portable fallback;
5. metrics at kernel, model, node, network, and task levels;
6. an ablation separating sequence-operator gains from FedAvg/FedProx communication effects; and
7. how hardware-correlated participation could bias the learned anomaly detector.

## 19) Self-assessment rubric and answer-before-feedback prompt

Score each dimension from 0 to 4, for a maximum of 20:

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| SSM foundations | cannot state recurrence | recalls state | explains discretization/LTI | connects LTI to convolution | derives and checks dimensions |
| Selective mechanism | says “it remembers” | names parameters | explains `Delta/B/C` | connects gating to compression | predicts failure cases |
| Systems mechanism | says “linear” | names scan | explains fusion/recompute | derives associative composition | maps hardware crossover factors |
| Evidence literacy | repeats headline | cites one result | separates synthetic/real/systems | interprets ablations and controls | identifies missing evidence |
| Applied reasoning | incomplete | generic model choice | workable architecture | justified fallbacks/metrics | clean multi-level bias-aware ablation |

Interpretation: `0-5` revisit recurrence and memory; `6-10` partial understanding; `11-15` operational understanding with gaps; `16-18` strong; `19-20` research-ready explanation.

> Before asking for explanations, answer the five questions and the design exercise in your own words. Label each important statement as **paper-supported**, **your inference**, or **deployment assumption**. I will then score the rubric, correct misconceptions, explain the weak points, and update the vault. The answer key remains intentionally unrevealed.
