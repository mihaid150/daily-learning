---
type: evaluation-session
evaluation_id: EV-I-P005-2026-08-18-Q3
date: 2026-08-18
evaluation_type: incremental-formative
papers:
  - "[[P005 - Mamba]]"
  - "[[P014 - Transformers are SSMs]]"
concepts:
  - "[[GPU Memory Hierarchy]]"
architectures:
  - "[[Mamba]]"
status: partial-in-progress
---

# Evaluation EV-I-P005-2026-08-18-Q3

## Scope

Incremental review of P005 assessment Question 3: where the real latency/energy crossover lies on fog GPUs, NPUs, and CPUs. No aggregate score is assigned during the question-by-question assessment.

## Response evidence

Mihai usefully connected workload choice to compressed-state versus exact-retrieval requirements and anticipated that accelerator parallelism and kernel support affect performance. However, the response did not define a crossover, identify the competing implementations, or supply measurements. The proposed GPU-to-NPU-to-CPU difficulty ordering is unsupported and may reverse with model size, operator support, memory movement, precision, batch size, thermal limits, and optimized kernels.

## Feedback

- Correct intuition: workload semantics and hardware utilization both influence the architecture decision.
- Missing definition: a latency crossover is where two systems have equal end-to-end latency; an energy crossover is where they consume equal joules per request or token while meeting the same quality target.
- Evidence boundary: P005 benchmarks an NVIDIA A100 GPU and does not establish fog-GPU, NPU, or CPU crossovers.
- Required experiment: sweep sequence length, batch size, model size, precision, and generation length on each device; compare Mamba with an optimized Transformer at matched quality; measure prefill latency, decode latency/token, peak memory, average power, joules/request, and thermal throttling.
- Retrieval quality must be controlled separately. If attention is needed for accuracy, comparing a lower-quality recurrent output against a higher-quality attention output is not a valid energy crossover.

## Mastery and gap update

The answer shows transfer intuition but introduces `GAP-016`, an evidence-and-experimental-design gap: architecture semantics were substituted for empirical crossover measurement, and an unsupported hardware ranking was asserted.

## Remediation and reassessment

- Action: define the equality point, controlled variables, quality constraint, and directly measured metrics before predicting a crossover.
- Trigger: next P005 systems, deployment, latency, or energy answer.
- Success criterion: propose a controlled device-by-workload benchmark and refrain from claiming an ordering before measurement.

## Curriculum decision

Continue the incremental P005 assessment. Reuse the kernel-versus-whole-model distinction from [[P014 - Transformers are SSMs]] and later schedule a constrained-device paper or experiment.
