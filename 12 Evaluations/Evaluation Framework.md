---
type: evaluation-framework
status: active
created: 2026-07-19
updated: 2026-07-19
---

# Evaluation Framework

## Purpose

Measure what Mihai can retrieve, explain, transfer, combine, critique, and turn into defensible research or engineering decisions. Every evaluation must produce:

1. evidence of current capability;
2. a structured diagnosis of gaps;
3. a curriculum decision; and
4. a reassessment condition when remediation is required.

## Evaluation-event scope and persistence

The framework applies to every knowledge-evaluating interaction, not only scheduled evaluations. Paper-end questions, free-form discussions, quizzes, oral defenses, design reviews, transfer checks, and remediation attempts all produce evaluation evidence.

After giving feedback, persist the event in the same task. At minimum record the prompt/scope, Mihai's answer or a faithful summary, what was correct and incorrect, only the dimensions actually tested, gap evidence and status, mastery evidence, curriculum action, and reassessment condition. Link the session from the affected paper or lesson when one is central. Update the ledger and gap register even when the outcome is strong or no new gap is found.

Use a compact session note for lightweight formative checks and the full template for substantial evaluations. Never fabricate a confidence score or dimension score that was not elicited or evidenced.

## Curriculum objectives

The evaluation program supports the tracks in [[Curriculum Strategy]]:

- understand foundational mechanisms and their assumptions;
- compare competing methods conditionally rather than declaring universal winners;
- connect algorithms, architectures, systems, and evidence;
- transfer ideas across federated learning, distributed systems, sequence modeling, RL, LLM training, and constrained deployment;
- distinguish demonstrated results from speculation;
- diagnose system and experimental failures;
- identify credible literature gaps;
- propose falsifiable, feasible solutions and experiments; and
- calibrate confidence to the strength of evidence.

## Evaluation portfolio

### E1 — Delayed reconstruction

Closed-note reconstruction of a paper's problem, mechanism, central evidence, assumptions, limitation, and connections. Use 2–7 days after study or when retention is uncertain.

### E2 — Paper-pair comparison

Compare two related or competing papers across problem, assumptions, mechanism, cost, evidence, failure modes, and deployment fit. End with a conditional recommendation.

### E3 — Concept-integration challenge

Solve a problem requiring multiple papers or tracks. Credit only correctly integrated concepts; name-dropping earns no integration credit.

### E4 — Technical autopsy

Diagnose a failing system or misleading result. Require competing hypotheses, discriminating evidence, corrective experiments, and safeguards.

### E5 — Literature-gap analysis

After a coherent topic cluster, create a taxonomy, identify shared assumptions and unresolved problems, and attempt to falsify the proposed gap through adversarial literature search.

### E6 — Solution analysis

Compare at least three solution families for a validated gap. Finish with pursue, cheap feasibility test, monitor, or reject.

### E7 — Research proposal and defense

Form a falsifiable hypothesis, method, baselines, metrics, ablations, resource budget, risks, and abandonment conditions. Follow with adaptive reviewer-style questions.

### E8 — Multi-track capstone

Create a substantial artifact combining several curriculum tracks: research proposal, benchmark, architecture decision record, replication-extension plan, or prototype specification.

## Gap taxonomy

- **Recall:** key information cannot be retrieved.
- **Conceptual:** facts are remembered but causal understanding is incorrect.
- **Assumption:** a method is applied outside its valid conditions.
- **Transfer:** knowledge cannot be used in a new setting.
- **Integration:** individually understood ideas are combined incompatibly.
- **Evidence:** conclusions exceed the experimental or theoretical support.
- **Comparison:** alternatives cannot be evaluated conditionally.
- **Experimental:** baselines, metrics, controls, ablations, or statistics are inadequate.
- **Research:** novelty, feasibility, or literature coverage is misjudged.
- **Communication:** reasoning cannot be expressed precisely enough to inspect.
- **Calibration:** confidence does not match answer quality or evidence strength.

## Scoring

Score only dimensions relevant to the evaluation from 0–4:

- 0 — absent or fundamentally incorrect;
- 1 — fragmentary; major misconceptions or unsupported decisions;
- 2 — partially correct but important gaps limit reliable use;
- 3 — correct and usable, with minor omissions;
- 4 — precise, transferable, evidence-aware, and resilient under challenge.

Core dimensions:

1. conceptual correctness;
2. assumption awareness;
3. evidence discipline;
4. cross-paper integration;
5. transfer;
6. experimental reasoning;
7. tradeoff and failure analysis;
8. research judgment;
9. communication precision; and
10. confidence calibration.

Do not reduce the outcome to an average. Report the dimension profile, strongest evidence, most consequential gap, and confidence in the diagnosis.

## Mastery states

- **Unassessed:** no evaluation evidence beyond lesson exposure.
- **Recognized:** can identify the idea when prompted.
- **Reconstructed:** can explain it without notes.
- **Applied:** can use it in a new but bounded problem.
- **Integrated:** can combine it correctly with other ideas.
- **Critiqued:** can evaluate assumptions and evidence.
- **Research-ready:** can use it in a defensible proposal or experiment.

Mastery is recorded per concept or cluster, not assigned globally to a person.

## Interactive session rules

1. State scope, objectives, allowed resources, and expected time.
2. Ask one phase at a time when later prompts could leak earlier answers.
3. Request a confidence rating from 0–100 for major answers.
4. Do not disclose model answers until Mihai answers or explicitly ends the attempt.
5. Use follow-up questions to distinguish a knowledge gap from ambiguous wording.
6. Separate factual correction from curriculum recommendation.
7. End with a short remediation plan and a concrete reassessment trigger.

## Coherence-based cadence

Calendar dates provide near-term structure, but topic closure—not a monthly boundary—triggers advanced evaluation.

A cluster is coherent when it has:

- at least two papers with a direct comparison or extension relationship; and
- sufficient shared concepts to support a meaningful synthesis.

A cluster is ready for gap analysis when it normally has three to six papers spanning at least two approach families or evidence perspectives. If the literature is too narrow, schedule comparison or integration first and defer gap claims.
