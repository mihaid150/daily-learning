---
type: concept
kg_schema: 1
status: seed
review_priority: high
tags:
  - state-space-model
  - selectivity
  - long-context
requires:
  - "[[State Space Model]]"
introduced_by:
  - "[[P005 - Mamba]]"
uses:
  - "[[Selective Scan]]"
contrasts_with:
  - "[[Self-Attention]]"
---

# Definition

A selective state space model makes key recurrence parameters functions of the current input. In Mamba, the discretization step `Delta` and the input/output projections `B` and `C` vary by token, so the model can decide what to write into state, what to retain, and what to expose as output.

# Mechanism

An ordinary linear time-invariant SSM uses the same dynamics at every step. A selective SSM instead computes token-dependent parameters and applies

$$
h_t=\bar A_t h_{t-1}+\bar B_t x_t,\qquad y_t=C_t h_t.
$$

Large learned `Delta_t` values behave like a stronger reset toward the current input; small values preserve prior state and largely ignore a transient input. Because the parameters now vary with time, the recurrence is no longer equivalent to one fixed convolution and is evaluated with [[Selective Scan]].

# Why it matters

The mechanism targets a weakness of prior LTI SSMs on discrete, information-dense sequences: constant dynamics cannot decide, from content, which irregularly spaced items deserve memory. It preserves linear sequence scaling while making the finite recurrent state content-aware.

# Evidence and papers

Introduced as the principal modeling contribution of [[P005 - Mamba]]. The authors validate selectivity with selective-copying and induction-head tasks and with language-model ablations. Primary source: [Sections 3.1-3.5 and 4.6](https://arxiv.org/html/2312.00752#S3).

# Failure modes and boundaries

- A fixed-size state remains a compression bottleneck and is not direct random access to every prior token.
- Selection can weaken the continuous-signal inductive bias of LTI SSMs; the paper explicitly calls this a “no free lunch” tradeoff.
- “Million-length” evidence in the paper comes from synthetic, DNA, and audio experiments, not million-token natural-language evaluation.

# Related nodes

- [[State Space Model]]
- [[Selective Scan]]
- [[Mamba]]
- [[Self-Attention]]

