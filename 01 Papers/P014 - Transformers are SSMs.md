---
id: P014
type: paper
kg_schema: 1
title: "Transformers are SSMs: Generalized Models and Efficient Algorithms Through Structured State Space Duality"
short_title: Mamba-2 and SSD
authors:
  - Tri Dao
  - Albert Gu
year: 2024
venue: ICML
status: lesson-created
date_studied: 2026-08-18
difficulty: advanced
score:
paper_type: targeted-architecture-successor
topics: [state-space-model, structured-matrices, efficient-sequence-modeling, mamba-2, associative-recall]
zotero_key:
doi: "10.48550/arXiv.2405.21060"
arxiv_id: "2405.21060"
previous_paper: "[[P013 - Online Softmax]]"
next_paper:
requires:
  - "[[State Space Model]]"
  - "[[Selective State Space Model]]"
  - "[[Self-Attention]]"
introduces:
  - "[[Structured State Space Duality]]"
  - "[[Mamba-2]]"
extends:
  - "[[P005 - Mamba]]"
addresses:
  - "[[Quadratic Attention Complexity]]"
uses:
  - "[[GPU Memory Hierarchy]]"
contrasts_with:
  - "[[P001 - Attention Is All You Need]]"
related_to:
  - "[[P004 - FlashAttention]]"
  - "[[P011 - FlashAttention-2]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P014/P014-fig01-original-architecture.png"
review_1: 2026-08-19
review_2: 2026-08-25
review_3: 2026-09-17
---

# Central idea

## 1) Paper identification and why it matters

**Paper:** *Transformers are SSMs*, Tri Dao and Albert Gu, ICML 2024. Primary sources: [arXiv](https://arxiv.org/abs/2405.21060), [official ICML/OpenReview PDF](https://openreview.net/pdf?id=ztn8FCR1td), and [official code](https://github.com/state-spaces/mamba).

The paper connects structured SSMs and attention-like matrix mixers through semiseparable matrices. This dual view yields the SSD algorithm and Mamba-2: a more parallel, tensor-core-friendly successor to Mamba. It is especially relevant now because it tests the fixed-state retrieval bottleneck raised in Mihai's P005 assessment.

### Learning objectives

- Explain recurrent, quadratic, and blockwise forms of the same SSD transformation.
- Trace how information is written, decayed, and read from finite state.
- Explain why chunking enables tensor-core matmuls without losing linear global scaling.
- Interpret the Mamba-2, Transformer++, and hybrid evidence without overgeneralizing.
- Design a retrieval-sensitive deployment test.

# Context

## 2) Prerequisites and key concepts

An SSM updates state as `h_t = A_t h_{t-1} + B_t x_t` and reads `y_t = C_t^T h_t`. A semiseparable matrix compactly represents the causal influence of every earlier input on every later output. Kernel attention replaces softmax with a finite feature map, permitting a recurrent form. Tensor cores are GPU units optimized for dense matrix multiplication.

## 3) Historical and technical context

Transformers provide content-addressable retrieval but pay quadratic training cost and context-growing KV memory. S4 and Mamba provide linear sequence scaling and constant-size inference state. Mamba's selective scan made input-dependent recurrence practical, but its scan did not exploit tensor cores as effectively as dense attention kernels.

# Problem

## 4) Problem addressed

The theoretical problem is to unify useful SSM and attention formulations. The systems problem is to compute selective recurrence efficiently on modern accelerators. The modeling problem is to preserve useful long-context capacity despite finite recurrent memory.

# Challenges identified

## 5) Challenges identified

- General selective SSMs are not ordinary attention.
- A purely sequential recurrence underuses massively parallel GPUs.
- A fixed state must encode a growing number of independent facts.
- Fair architecture comparisons require matched data, tokenizers, parameters, and training budgets.

# Research gap

## 6) Related literature and what gap remained

Linear attention connected kernel attention to RNNs; S4 connected recurrence and convolution; Mamba added input-dependent selectivity; FlashAttention-2 optimized exact softmax attention. What remained was a broader structured-matrix theory and an algorithm combining recurrent global communication with local matrix multiplication, plus a scalable architecture derived from it.

# Proposed solution

## 7) Proposed solution

**Authors' contribution:** identify SSMs with semiseparable matrices, define structured masked attention, isolate their SSD intersection, compute it chunkwise, and build Mamba-2 around the resulting layer.

**Tutor interpretation:** SSD is a change of computational viewpoint. Inside a chunk, use an attention-like matrix form; across chunks, pass compact recurrent state. The representation stays finite even though training becomes more parallel.

# Architecture

## 8) Architecture and system design

Mamba-2 projects `A`, `B`, `C`, and `X` in parallel, applies a short convolution and activation, runs SSD, normalizes its output, gates it, and projects back to model width. Compared with Mamba-1, it removes sequential input projections and supports cleaner tensor parallelism.

# Figures and Diagrams

![[99 Assets/Diagrams/P014/P014-fig01-original-architecture.png]]

**Caption:** Figure 6 compares the sequential Mamba block with the parallel Mamba-2 block. Mamba-2 generates `A,B,C,X` at the block entrance rather than deriving SSM parameters after another projection path, and adds normalization around the SSM output.

**Source:** [official paper, Figure 6, PDF page 23](https://arxiv.org/pdf/2405.21060#page=23). **Provenance:** cropped original, visually verified against the rendered page and caption.

# Core equations

## 9) Algorithms, equations, or mechanisms

For scalar-identity transitions, `h_t = a_t h_{t-1} + B_t x_t`, `y_t = C_t^T h_t`. Expanding gives `y_t = sum_{s<=t} C_t^T (prod_{j=s+1}^t a_j) B_s x_s`. The product is a learned causal decay mask; the `C_t^T B_s` term resembles an attention score without softmax.

**Worked example:** let scalar state start at 0. Fact A writes `+1`; a distractor with `a=.5` makes the retained contribution `.5`; Fact B writes `+2`, giving state `2.5`. Another `.5` decay leaves `1.25`. A single scalar cannot uniquely reconstruct both independent facts from `1.25`; increasing state dimension creates more storage directions, while attention can directly revisit separate token values.

The SSD algorithm divides a length-`T` sequence into chunks of length `Q`. Diagonal chunks use quadratic matrix multiplication; off-diagonal influence is summarized in recurrent states passed between chunks. The main controls are state size `N`, head size `P`, chunk length `Q`, and attention-layer ratio. Larger `N` improves capacity but costs memory/compute; larger `Q` increases local quadratic work but improves matmul utilization; too little attention worsens direct retrieval, while too much restores quadratic cost.

# Experimental setup

## 10) Implementation and experimental setup

The paper trains models from about 125M to 2.7B parameters on the Pile using GPT-style recipes. Scaling-law runs use Chinchilla-like token budgets; full downstream models use 300B tokens. Kernel timing uses an NVIDIA A100 80GB PCIe GPU. MQAR stresses storage and retrieval of multiple key-value pairs.

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

| Item | Role | Important details |
| --- | --- | --- |
| Pile | pretraining/validation | matched tokenizer/data comparisons where stated |
| MQAR | controlled retrieval stress test | varies sequence length and number of associations |
| Baselines | Mamba, Transformer++, Pythia, Based, attention | architecture, scaling, and recall comparisons |
| Metrics | perplexity, zero-shot accuracy, kernel time | quality and systems evidence remain distinct |

# Results

## 12) Results and what they actually demonstrate

The SSD kernel is reported 2-8x faster than Mamba's fused scan at state size 64 and faster than FlashAttention-2 from sequence length 2K in the tested setup. Mamba-2-2.7B scores Pile perplexity 6.09 and average zero-shot accuracy 60.2 versus Mamba-2.8B at 6.22/59.9. On a matched 2.7B hybrid study, six attention layers improve Pile perplexity from 6.09 to 5.95 and average accuracy from 60.2 to 61.0.

On MQAR, larger state sizes consistently improve performance, and Mamba-2 outperforms Mamba-1 even at controlled state size; the authors do not isolate which architectural change causes all of that gain.

# What the results demonstrate

- Structured recurrence can be reformulated to exploit matrix-multiplication hardware.
- State capacity matters for independent-fact recall.
- A small attention fraction can complement fixed-state sequence mixers.

# What the results do not demonstrate

- Mamba-2 is not proven superior to every Transformer, workload, context length, or accelerator.
- SSD is not equivalent to arbitrary softmax attention.
- Better aggregate benchmark scores do not remove worst-case finite-state retrieval limits.

# Assumptions

- The recurrent transition has the SSD scalar-identity structure.
- Reported efficiency depends on tested kernels, shapes, precision, and A100 hardware.
- Constant-size inference state is valuable only if task accuracy remains acceptable.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

Finite state can collide or overwrite independent facts; very short sequences may favor Transformer blocks with efficient MLPs; SSD omits softmax and cannot reproduce all attention maps; the paper evaluates models only to 2.7B and does not establish frontier-scale behavior; aggregate language benchmarks weakly expose exact retrieval failures.

# My understanding

Complete after assessment.

# Misconceptions corrected

Complete after assessment.

# Conclusions and practical implications

## 14) Conclusions and practical implications

SSD is valuable both as theory and as an implementation recipe: choose an algebraic form that matches the hardware and execution phase. For deployment, treat fixed state as a bounded memory resource and benchmark retrieval load, not just sequence length.

# Connections

## 15) Connections to previous papers and how the area is evolving

Mamba-2 extends [[P005 - Mamba]], borrows hardware-aware thinking from [[P004 - FlashAttention]] and [[P011 - FlashAttention-2]], and clarifies a contrast with [[P001 - Attention Is All You Need]]. The hybrid results point toward systems that combine recurrent compression with sparse direct retrieval.

# Compact glossary

## 16) Compact glossary

- **Semiseparable matrix:** structured causal matrix with compact off-diagonal factors.
- **SSD:** models with both SSM-recurrent and structured-attention-like forms.
- **State expansion `N`:** recurrent capacity per head.
- **Chunk:** local block computed by matmul before recurrent summaries cross blocks.
- **MQAR:** task requiring retrieval of several key-value associations.

# Open questions

- Can adaptive external memory preserve linear average cost while avoiding worst-case fact collisions?
- Which Mamba-2 block change causes its controlled-state MQAR improvement?

# Applied relevance

For a cloud-fog-edge event model, SSD can keep bounded device memory while attention or external storage handles rare exact retrieval. Measure accuracy by number of independent active events, not only total tokens.

# Assessment

## 17) Five learning questions of increasing difficulty

1. What two computational forms does SSD give for the same sequence transformation?
2. Why can chunkwise matmul outperform a fused scan while preserving linear global scaling?
3. How do state size and attention differ as mechanisms for retrieving independent facts?
4. Why does the 2-8x kernel result not prove that a whole Mamba-2 model is always faster?
5. When would you choose pure Mamba-2, a hybrid, or a Transformer for an edge-to-cloud system?

## 18) Applied design or reasoning exercise

Design an incident-monitoring model for 100 edge sensors where queries may request one of 50 independent events from the last hour. Specify state size, chunking, any attention/external-memory layer, device/cloud split, latency and recall metrics, and an ablation varying fact count while holding sequence length fixed.

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | absent | terms named | mostly correct | precise | transferable |
| Mechanism | absent | vague | traces one form | links all forms | diagnoses tradeoffs |
| Evidence | absent | claim only | one result | scoped comparison | critical synthesis |
| Critical analysis | absent | generic | one limit | assumptions separated | failure tests proposed |
| Applied reasoning | absent | sketch | plausible design | metrics/ablation | justified tradeoffs |

> Answer the five questions and applied exercise in your own words. I will evaluate the response, correct misconceptions, explain weak points, and update the vault afterward.

# Flashcards

Add only after assessment.

# Review schedule

- First review: 2026-08-19
- Second review: 2026-08-25
- Third review: 2026-09-17
