---
type: evaluation-session
evaluation_id: EV-I-P005-2026-08-18-Q4
date: 2026-08-18
evaluation_type: incremental-formative
papers:
  - "[[P005 - Mamba]]"
  - "[[P014 - Transformers are SSMs]]"
concepts:
  - "[[Selective State Space Model]]"
architectures:
  - "[[Mamba]]"
status: partial-in-progress
---

# Evaluation EV-I-P005-2026-08-18-Q4

## Scope

Incremental review of P005 assessment Question 4: how recurrent state should be reset or persisted across packed documents, users, sessions, and sensor episodes. No aggregate score is assigned during the question-by-question assessment.

## Response evidence

Mihai correctly recognized that state persistence requires a retention decision and that useful information should be distinguished from information that should be removed. However, the response treated all cases as continuous multimodal streams and focused on choosing fixed-state size. The central issue is instead whether a boundary denotes continuity or independence, plus isolation, consent, expiry, and recoverability.

## Feedback

- Correct intuition: persistence must be calibrated; indiscriminate retention is undesirable.
- Packed documents: reset or mask state at every document boundary so one document cannot influence another. Mamba-2 describes setting the transition to zero at sequence boundaries when processing variable-length packed examples.
- Users: maintain strictly separate state per user and reset on identity/tenant changes; never share latent state across users.
- Sessions: persist only when continuity is intended and authorized; otherwise reset. If persisted, attach identity, model version, TTL, encryption/access policy, and explicit invalidation.
- Sensor episodes: reset at real episode boundaries such as a new trip, machine cycle, or patient encounter; preserve slow-changing calibration or device-health context in a separate explicit store rather than allowing it to leak implicitly through all recurrent state.
- State size does not solve contamination. A larger state can preserve more irrelevant or private information as easily as useful information.

## Mastery and gap update

The response shows emerging retention-policy reasoning but introduces `GAP-017`: boundary isolation and lifecycle controls were omitted, and unrelated streams were treated as continuous.

## Remediation and reassessment

- Action: classify each boundary as `hard reset`, `authorized continuation`, or `separate explicit memory` and justify privacy and task semantics.
- Trigger: next P005 deployment, packed-sequence, session, or sensor-state answer.
- Success criterion: provide distinct policies for documents, users, sessions, and episodes, including at least one lifecycle control.

## Curriculum decision

Continue the incremental P005 assessment. Reuse the Mamba-2 packed-sequence reset mechanism while keeping broader application policies labeled as deployment design rather than claims evaluated by P005.
