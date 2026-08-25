---
type: evaluation-session
evaluation_id: EV-I-P005-2026-08-18-Q2
date: 2026-08-18
evaluation_type: incremental-formative
papers:
  - "[[P005 - Mamba]]"
  - "[[P014 - Transformers are SSMs]]"
concepts:
  - "[[Self-Attention]]"
  - "[[Selective State Space Model]]"
architectures:
  - "[[Mamba]]"
status: partial-in-progress
---

# Evaluation EV-I-P005-2026-08-18-Q2

## Scope

Incremental review of P005 assessment Question 2: which tasks need explicit token-token routing rather than learned compression. No aggregate score is assigned while the assessment proceeds one question at a time.

## Response evidence

Mihai associated explicit routing with attention, which identifies the relevant mechanism. However, “tasks that are more independent” does not specify the task property that makes routing valuable and does not provide examples.

## Feedback

- Correct direction: attention provides explicit content-dependent access between tokens.
- Missing criterion: a task benefits from explicit routing when it must retrieve, compare, copy, or bind particular earlier items with high fidelity instead of retaining only a compressed summary.
- Examples: exact key-value lookup, copying an identifier, matching distant entities, multi-query associative recall, source-grounded citation, and comparing two specific earlier statements.
- Important qualification: these tasks do not always strictly *require* attention; sufficiently large recurrent state, external memory, or a hybrid can sometimes solve them. Explicit routing is especially advantageous when the number or identity of relevant items varies and exact recall matters.

## Mastery and gap update

The answer provides partial mechanism recognition but confirms `GAP-015`: the explanation still needs an operational distinction between independent facts and exact access to particular stored items. Gap status advances from `candidate` to `active` because the same precision issue appears in two consecutive answers.

## Remediation and reassessment

- Action: answer routing questions using the verbs `retrieve`, `copy`, `compare`, and `bind`, plus one concrete task.
- Trigger: the next P005 answer involving attention-versus-state tradeoffs.
- Success criterion: state both the task property and a justified example, without claiming attention is the only possible implementation.

## Curriculum decision

Continue the incremental P005 assessment and reuse the pure-SSD versus hybrid-attention evidence from [[P014 - Transformers are SSMs]].
