---
type: evaluation-session
evaluation_id: EV-F-P004-2026-07-19
date: 2026-07-19
evaluation_type: formative-paper-assessment
papers:
  - "[[P004 - FlashAttention]]"
concepts:
  - "[[FlashAttention]]"
  - "[[GPU Memory Hierarchy]]"
  - "[[IO Complexity]]"
  - "[[Self-Attention]]"
architectures:
  - "[[Cloud-Fog-Edge Architecture]]"
status: complete
---

# EV-F-P004-2026-07-19 - FlashAttention Formative Assessment

## Scope and evidence

Mihai answered all four open questions, the five P004 learning questions, and the six-part hierarchical cloud-fog-edge exercise in free-form written form. Confidence ratings and a post-correction transfer check were not collected, so confidence calibration and correction retention remain unassessed.

## What was demonstrated

- Correctly identified HBM-SRAM data movement as FlashAttention's central target.
- Correctly stated that dense FlashAttention retains quadratic arithmetic.
- Understood recomputation as a profitable exchange of extra GPU arithmetic for fewer expensive HBM reads.
- Recognized that compiler selection and scheduling must account for heterogeneous accelerators.
- Identified latency, bandwidth, FLOPs, model size, and power as relevant deployment measurements.

## Corrections and gaps

- The avoided quadratic tensors are the full attention score/probability matrices `S` and `P`; dense arithmetic remains `O(N^2 d)`.
- Exact blockwise softmax requires rescaling the old maximum, exponential sum, and partial output whenever a new block has a larger maximum. Merely computing a maximum and denominator does not explain why independent blocks merge exactly.
- Figure 2 is a single-GPU bottleneck diagnosis: more FLOPs but much less HBM traffic and lower time indicate memory-I/O-bound execution, not waiting for a slower GPU.
- Standard dense attention and exact FlashAttention compute the same attention function within numerical tolerance. Block-sparse attention changes the function and may lose quality. Latency and memory must be measured rather than assumed to rank identically.
- Hardware tier alone does not determine the attention choice. Short edge sequences or unsupported accelerators may favor standard/reference attention; sparse attention requires task-level quality validation.
- A fallback means dispatching to a supported reference/SDPA implementation, not avoiding fusion while preserving the same unsupported kernel.
- Exact-kernel acceptance should compare outputs and gradients within tolerance and verify matched task metrics/training behavior; it does not require materializing every intermediate in production.
- A clean ablation holds distributed configuration fixed while changing only the attention kernel, then holds the kernel fixed while changing communication.
- Hardware-correlated availability can overrepresent fast sites and underrepresent slow sites whose data distributions differ. Power consumption answers the energy-metric item, not the participation-bias item.

## Open-question feedback

1. A multi-level I/O model should price bytes, time, capacity, concurrency, and energy across registers/SRAM, HBM, host memory, accelerator links, and the network. Maximizing reuse is central, but data cannot always remain at the closest level because capacity and occupancy constrain tile size.
2. Compiler support is likely to combine legality constraints, analytical cost models, profiling/autotuning, and runtime dispatch by shape and hardware. Continuous live rescheduling is possible, but kernel choice is more commonly selected from validated implementations than optimized from scratch during every execution.
3. Longer context is useful when its marginal information improves held-out task quality. Attention weights alone are not a reliable usefulness criterion: a high weight is not proof of causal value, and useful context may act through multiple layers. Compare quality across lengths and use truncation/removal controls while checking position-distribution shift.
4. Dynamic exact-versus-sparse selection should use sequence length, accelerator support, latency/energy budget, and a validated quality-loss bound. Exact attention is the safe semantic baseline; sparse attention is selected only when its saved compute is needed and its task degradation is acceptable.

## Dimension profile

| Dimension | Score 0-4 | Evidence | Confidence in diagnosis |
|---|---:|---|---|
| Conceptual correctness | 2 | Core memory-hierarchy idea is correct; exact-versus-sparse semantics and bottleneck diagnosis need correction | high |
| Assumption awareness | 2 | Heterogeneous hardware recognized, but tier-based placement was overgeneralized | medium |
| Evidence discipline | 2 | Correct qualitative tradeoff; several latency, correctness, and quality rankings were asserted without measurements | high |
| Cross-paper integration | not assessed | No substantive paper-to-paper comparison was required | high |
| Transfer | 2 | Produced a cloud-fog-edge placement, but it needs capability checks and validated fallbacks | high |
| Experimental reasoning | 1 | Proposed resource scaling does not isolate kernel gains from communication gains | high |
| Tradeoff and failure analysis | 2 | Named resource tradeoffs; kernel availability, exactness, and quality risks were incomplete | high |
| Research judgment | not assessed | No novelty or literature judgment was tested | high |
| Communication precision | 2 | Central intent was clear, but several answers did not match the requested level or metric | medium |
| Confidence calibration | not assessed | No confidence ratings were requested | high |

## Lesson-rubric result

| Dimension | Score 0-4 | Rationale |
|---|---:|---|
| Concepts | 2 | Defines the HBM/SRAM purpose and quadratic arithmetic correctly |
| Mechanism | 2 | Understands tiling/recomputation, but not the exact online-softmax merge |
| Evidence | 2 | Connects traffic to runtime, but misdiagnoses the controlled Figure 2 result |
| Critical analysis | 1 | Exact versus sparse, fallbacks, and quality risks remain confused |
| Applied reasoning | 1 | Generic tier placement and a confounded ablation |

**Total: 8/20 — partial understanding.** This is diagnostic, not a global ability score.

## Gap diagnosis

| Gap ID | Type | Affected node or objective | Evidence | Severity | Status |
|---|---|---|---|---|---|
| GAP-004 | Conceptual | [[FlashAttention]], online softmax | Did not explain rescaling/merging of old and new block statistics | moderate | candidate |
| GAP-005 | Conceptual | [[GPU Memory Hierarchy]], bottleneck diagnosis | Interpreted a single-GPU HBM experiment as heterogeneous multi-GPU waiting | moderate | candidate |
| GAP-006 | Comparison | exact versus sparse attention | Treated correctness and quality ordering incorrectly and assumed latency follows memory | moderate | candidate |
| GAP-007 | Experimental | multi-level systems ablation | Proposed scaling edge/fog/cloud resources rather than controlling kernel and communication independently | moderate | candidate |
| GAP-008 | Transfer | hardware-correlated participation | Answered the fairness-bias prompt with power consumption | moderate | candidate |

## Mastery update

For the sequence-model and ML-systems cluster, this event supports **Reconstructed** evidence for the basic I/O-aware motivation but only **Recognized/partial** evidence for online-softmax exactness, controlled bottleneck diagnosis, and deployment validation. Applied mastery is not yet established.

## Curriculum decision

- Use a worked two-block online-softmax merge in the next relevant explanation.
- Revisit the difference between mathematical exactness, finite-precision tolerance, sparsity, and task quality.
- Require measurement categories at kernel, model, node, and network levels in future system designs.
- Reuse a two-factor kernel-by-communication ablation in EV003.
- Do not add a prerequisite paper yet; targeted remediation is sufficient before the scheduled multi-paper synthesis.

## Remediation and reassessment

- **Action:** redo a short four-part transfer check: merge two score blocks, diagnose a roofline/HBM table, choose a fallback for an unsupported fog GPU, and specify a 2x2 kernel/communication experiment.
- **Priority:** before or during EV003.
- **Success criterion:** exact block merge is derived; standard and exact FlashAttention are correctly separated from sparse attention; the bottleneck is inferred from measurements; and the ablation changes one systems layer at a time.
- **Reassessment:** EV003 on 2026-07-24 or an earlier short targeted review.

## Result summary for ledger

Correct core I/O intuition and recomputation tradeoff; targeted work is needed on online-softmax exactness, single-GPU bottleneck diagnosis, exact-versus-sparse comparison, fallbacks, and controlled multi-level ablations.
