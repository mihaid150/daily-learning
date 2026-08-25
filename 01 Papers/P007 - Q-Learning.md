---
id: P007
type: paper
kg_schema: 1
title: "Q-learning"
short_title: Q-Learning
authors:
  - Christopher J. C. H. Watkins
  - Peter Dayan
year: 1992
venue: Machine Learning
status: lesson-created
date_studied: 2026-07-18
delivery_mode: on-demand-bonus
difficulty: intermediate
score:
paper_type: foundational-reinforcement-learning
topics:
  - reinforcement-learning
  - q-learning
  - temporal-difference-learning
  - dynamic-programming
  - markov-decision-process
  - off-policy-learning
  - stochastic-approximation
  - convergence
zotero_key:
doi: "10.1007/BF00992698"
arxiv_id:
previous_paper: "[[P006 - Lamport Clocks]]"
next_paper: "[[P008 - InstructGPT]]"
requires:
  - "[[Markov Decision Process]]"
  - "[[Temporal-Difference Learning]]"
  - "[[Bellman Optimality Equation]]"
addresses:
  - "[[Q-Learning Convergence]]"
uses:
  - "[[Q-Learning]]"
  - "[[Off-Policy Learning]]"
related_to:
  - "[[Exploration-Exploitation Tradeoff]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P007/P007-fig01-original-q-learning-update.png"
  - "99 Assets/Diagrams/P007/P007-fig02-original-convergence-theorem.png"
review_1: 2026-07-19
review_2: 2026-07-25
review_3: 2026-08-17
---

# Central idea

## 1) Paper identification and why it matters

Christopher J. C. H. Watkins and Peter Dayan's *Q-learning* appeared as a technical note in *Machine Learning*, volume 8, pages 279-292, in May 1992. Primary sources: [Springer publisher page and DOI](https://doi.org/10.1007/BF00992698) and the [author-hosted original paper PDF](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf).

The method itself came from Watkins's 1989 thesis. The 1992 paper's central contribution is the detailed convergence proof: in a finite controlled Markov process, tabular Q-learning converges to the optimal action values with probability 1 under bounded rewards, repeated sampling, discounting, and suitable per-state-action learning rates. The publisher's abstract states this claim explicitly and also notes extensions to undiscounted absorbing environments and multiple updates per iteration [Springer](https://doi.org/10.1007/BF00992698).

Why it matters here: this is the vault's first reinforcement-learning paper and the bridge from prediction or supervised optimization to sequential decision-making. It supplies the conceptual base for deep Q-networks, agents, adaptive infrastructure, multi-agent learning, and federated reinforcement learning - while showing exactly how much later systems move beyond the original theorem.

### Learning objectives

After this lesson, Mihai should be able to:

- formulate a finite discounted [[Markov Decision Process]] and distinguish rewards, returns, state values, and action values;
- derive the tabular [[Q-Learning]] update from a sampled [[Bellman Optimality Equation]] backup;
- explain [[Temporal-Difference Learning]], model-free control, and [[Off-Policy Learning]];
- calculate and interpret a numerical Q update;
- state the convergence conditions and outline the action-replay proof; and
- diagnose why deep, distributed, partially observed, or multi-agent deployments fall outside the 1992 guarantee.

# Context

## 2) Prerequisites and key concepts

- A **state** `x` is the information used to predict the next transition and choose an action. The Markov assumption requires that this information be sufficient for the next reward/state distribution.
- An **action** `a` is a control choice available to the agent.
- A **policy** `pi(a|x)` specifies how actions are selected in each state. A deterministic policy chooses one action per state.
- A **reward** `r_n` is one immediate scalar signal. A **return** aggregates future rewards, usually with discounting.
- The **discount factor** `gamma` weights a reward `s` steps in the future by `gamma^s`; the main paper assumes `0 < gamma < 1`.
- A **state value** `V^pi(x)` is the expected discounted return from state `x` under policy `pi`.
- An **action value** `Q^pi(x,a)` is the expected discounted return after taking action `a` in state `x`, then following `pi`.
- **Dynamic programming (DP)** computes recursive value equations when the transition probabilities and expected rewards are known.
- [[Temporal-Difference Learning]] updates from a reward plus a learned successor estimate, without waiting for the final outcome.
- **Model-free** means the learner does not first construct explicit estimates of every transition probability and expected reward.
- [[Off-Policy Learning]] means the data-generating behavior may differ from the greedy policy evaluated by the update target.
- **Almost sure convergence** means convergence occurs with probability 1 over the random experience sequence; it does not mean finite-time certainty.

## 3) Historical and technical context

Bellman-style dynamic programming supplied recursive optimal-control equations, but standard DP required a known environment model. Sutton's 1988 paper formalized temporal-difference prediction, which learns by comparing successive estimates rather than waiting only for terminal outcomes [Sutton 1988](https://doi.org/10.1007/BF00115009).

Watkins's 1989 thesis introduced Q-learning. The method combined one-step TD updates with a greedy successor value, allowing direct learning of optimal action values from experience. The 1992 article positions Q-learning as both model-free reinforcement learning and asynchronous dynamic programming, and it contrasts direct value learning with approaches that first estimate rewards and transitions and then plan as if that estimated model were correct [original paper, pages 279-280](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=1).

The important historical shift is from “how should an agent update?” to “under what exact conditions does this stochastic update recover the optimal control solution?”

# Problem

## 4) Problem addressed

The authors consider a finite agent-controlled Markov process. At episode or stage `n`, the agent observes state `x_n`, selects action `a_n`, receives bounded random reward `r_n`, and observes successor state `y_n`. The expected reward `R_x(a)` and transition law `P_xy[a]` are initially unknown.

The goal is to determine an optimal stationary policy that maximizes expected discounted reward. If the optimal action values `Q*(x,a)` were known, the control problem would be easy: select any action attaining `max_a Q*(x,a)`. The hard part is learning those values from sampled consequences without first learning the full model [original paper, pages 280-281](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=2).

# Challenges identified

## 5) Challenges identified

1. **Delayed consequences:** an action can change rewards many steps later, so immediate reward alone is insufficient.
2. **Unknown dynamics:** neither expected rewards nor transition probabilities are supplied.
3. **Bootstrapping:** the update target contains current estimates, so the target changes during learning.
4. **Exploration coverage:** untried actions cannot be proven suboptimal; the theorem therefore requires every state-action pair to be sampled indefinitely.
5. **Randomness:** sampled rewards and transitions are noisy, so convergence must be probabilistic.
6. **Asynchronous updates:** one table entry may be updated while the others remain unchanged.
7. **Learning-rate control:** steps must remain cumulatively large enough to correct initial error but eventually quiet enough to average noise.
8. **Representation:** the proof assumes a discrete lookup table; the authors explicitly warn that other representations may fail to converge correctly [page 281](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=3).

# Research gap

## 6) Related literature and what gap remained

Three precursor lines were relevant:

- **Dynamic programming:** computes optimal values from known reward and transition models.
- **Certainty-equivalent control:** estimates a model and repeatedly plans as though the estimate were correct; the paper notes that early model errors can be costly.
- **Temporal-difference learning:** Sutton's work provided incremental prediction mechanisms and convergence results, but prediction under a fixed process is not the same as learning optimal control actions.

Watkins's thesis had already outlined Q-learning and its convergence argument. The gap remaining for this paper was a detailed proof that the asynchronous, sample-driven optimality updates converge to the unique optimal action values under explicit conditions. The paper does not claim to be the first use of reinforcement learning or the first statement of Q-learning; it supplies the canonical theorem and proof [Springer references and abstract](https://doi.org/10.1007/BF00992698).

# Proposed solution

## 7) Proposed solution

**Intuition:** keep a table estimating how good each action is in each state. After observing one transition, compare the old estimate with a target consisting of the immediate reward plus the best currently estimated value at the next state. Move the visited table entry partway toward that target.

**Technical mechanism:** for the observed `(x_n,a_n,r_n,y_n)`, update only `Q(x_n,a_n)` using learning rate `alpha_n`; leave every other entry unchanged. The successor target uses `max_b Q(y_n,b)`, not necessarily the action the behavior will execute next.

**Authors' claim:** under their finite tabular assumptions, bounded rewards, repeated state-action sampling, discounting, and stochastic-approximation learning rates, `Q_n(x,a)` converges to `Q*(x,a)` for every pair with probability 1 [theorem, page 282](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=4).

**Tutor interpretation:** the lasting contribution is not just the update equation. It is the separation between a simple local learning mechanism and a global optimality guarantee whose assumptions can be audited one by one.

# Architecture

## 8) Architecture and system design

The paper's “architecture” is an agent-environment learning loop rather than a neural network:

1. **Environment state:** produces current discrete state `x_n`.
2. **Behavior rule:** chooses an action `a_n`. The paper does not prescribe epsilon-greedy; it requires the resulting experience to revisit every pair.
3. **Environment transition:** returns reward `r_n` and successor state `y_n`.
4. **Q lookup table:** stores one scalar for each state-action pair.
5. **Greedy target operator:** reads every action value at `y_n` and selects their maximum.
6. **TD updater:** changes only the visited entry using `alpha_n`.
7. **Controller:** an optimal policy is recovered by choosing a maximizing action after the estimates converge.

Storage is `O(|X||A|)`. A naive update reads `|A|` successor entries to compute the maximum, so its per-transition cost is `O(|A|)`. These complexity statements are a direct implementation interpretation of the lookup-table rule, not performance measurements reported by the paper.

Outside the design: neural function approximation, replay buffers, target networks, continuous action optimization, policy gradients, partial observability, safety constraints, distributed consensus, and multi-agent nonstationarity.

# Figures and Diagrams

## Primary figure: authors' update rule

![[99 Assets/Diagrams/P007/P007-fig01-original-q-learning-update.png]]

**Caption:** Page 281 defines the experience tuple, the piecewise tabular update, the greedy successor value, and the lookup-table/repeated-sampling boundary.

**Primary source:** [original paper, page 281](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=3).

**Provenance:** cropped original; rendered from the author-hosted paper PDF and visually verified on 2026-07-18.

**Teaching point:** the update touches one state-action entry, while the target evaluates all successor actions. The lower paragraphs are as important as the equation: they delimit the representation and coverage assumptions.

## Additional primary figure: theorem and proof construction

![[99 Assets/Diagrams/P007/P007-fig02-original-convergence-theorem.png]]

**Caption:** Page 282 states the per-pair learning-rate conditions and almost-sure convergence, then introduces the action-replay process used in the proof.

**Primary source:** [original paper, page 282](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=4).

**Provenance:** cropped original; rendered from the author-hosted paper PDF and visually verified on 2026-07-18.

**Teaching point:** “Q-learning converges” is incomplete unless the bounded-reward, repeated-visit, representation, discount, and learning-rate conditions travel with the claim.

# Core equations

## 9) Algorithms, equations, or mechanisms

### Discounted return and action value

For future rewards `r_t,r_{t+1},...`, a discounted return is

$$
G_t=\sum_{k=0}^{\infty}\gamma^k r_{t+k}.
$$

For policy `pi`,

$$
Q^\pi(x,a)=\mathbb{E}_\pi[G_t\mid x_t=x,a_t=a].
$$

`gamma` controls horizon. At `gamma=0`, only immediate reward matters. As `gamma` approaches 1, distant rewards matter more, but value magnitudes and effective horizon grow. The main proof uses `gamma<1` so sufficiently distant rewards have vanishing influence.

### Bellman optimality fixed point

$$
Q^*(x,a)=R_x(a)+\gamma\sum_y P_{xy}[a]\max_b Q^*(y,b).
$$

This equation says: take action `a`, average its immediate reward and possible successor states, then act optimally. If the model were known, dynamic programming could apply this expectation directly.

### Paper's tabular update

For the visited pair:

$$
Q_n(x_n,a_n)=(1-\alpha_n)Q_{n-1}(x_n,a_n)
+\alpha_n\left[r_n+\gamma V_{n-1}(y_n)\right],
$$

where

$$
V_{n-1}(y)=\max_bQ_{n-1}(y,b).
$$

All nonvisited entries remain unchanged. An equivalent modern TD-error form is

$$
\delta_n=r_n+\gamma\max_bQ_{n-1}(y_n,b)-Q_{n-1}(x_n,a_n),
$$

$$
Q_n(x_n,a_n)=Q_{n-1}(x_n,a_n)+\alpha_n\delta_n.
$$

`delta_n` is positive when the observed target is better than expected and negative when it is worse.

### Worked numerical example

Suppose

- old `Q(x,a)=2.0`;
- observed reward `r=1`;
- `gamma=0.9`;
- best successor estimate `max_b Q(y,b)=4.0`; and
- `alpha=0.25`.

Then

$$
\text{target}=1+0.9(4)=4.6,
$$

$$
\delta=4.6-2.0=2.6,
$$

$$
Q_{new}(x,a)=2.0+0.25(2.6)=2.65.
$$

The table does not jump fully to a noisy one-sample target; it moves 25% of the discrepancy.

### Learning-rate conditions

Let `n^i(x,a)` be the global episode index of the `i`th visit to pair `(x,a)`. For every pair, the theorem requires

$$
\sum_{i=1}^{\infty}\alpha_{n^i(x,a)}=\infty,
\qquad
\sum_{i=1}^{\infty}\alpha^2_{n^i(x,a)}<\infty.
$$

The first condition prevents learning from stopping too early; the second makes accumulated noise finite. A per-pair schedule proportional to `1/N(x,a)` has this qualitative behavior. A constant positive learning rate does not satisfy the square-summability condition, so the theorem does not promise exact convergence for it.

### Why the method is off-policy

The behavior action sequence may be exploratory, yet the target always uses a greedy `max`. Thus the learned target policy and data-generating behavior can differ. This modern off-policy interpretation follows from the mechanism; the 1992 paper does not organize the explanation around the later behavior-policy/target-policy vocabulary.

### Action-replay proof, intuitively

The proof constructs an artificial controlled Markov process from an infinite deck of experience cards `(x_t,a_t,y_t,r_t,alpha_t)`:

1. **Lemma A:** by construction and backward induction, the learned `Q_n(x,a)` equals the optimal action value at level `n` of this action-replay process.
2. **Lemma B:** repeated unbiased samples plus the two learning-rate conditions make the replay process's effective rewards and transitions approach those of the real process.
3. **Discounting:** after enough steps, the remaining tail contributes arbitrarily little, so close finite-horizon processes have close values.
4. Therefore the replay process's optimal values approach the real process's `Q*`; because those replay values are `Q_n`, the learned table converges.

This is an asymptotic identification argument, not a rate bound [proof overview, pages 282-285](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=4).

# Experimental setup

## 10) Implementation and experimental setup

This is a theoretical technical note. It reports no codebase, programming language, hardware, runtime, random seeds, neural architecture, hyperparameter sweep, or empirical experiment.

The formal setup is:

- a finite discrete state space and finite action collection;
- a stationary controlled Markov process;
- bounded stochastic rewards whose means depend on state and action;
- unknown transition and reward models;
- a discrete lookup table initialized arbitrarily;
- one sampled tuple per episode/stage;
- asynchronous entry-wise updates; and
- infinite experience satisfying pairwise coverage and learning-rate conditions.

The paper sketches two extensions: `gamma=1` for processes that inevitably reach absorbing goal states, and updating multiple Q entries per iteration. It says the proof does not trivially extend to the multi-step `TD(lambda)` form [discussion, pages 285-286](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=7).

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

| Empirical-paper role | What exists in this paper |
| --- | --- |
| Dataset | None; the input is an unbounded stochastic sequence of state-action-reward-next-state samples. |
| Benchmark environment | None reported. |
| Baselines | No measured baseline. The conceptual comparison is model-based/certainty-equivalent dynamic programming and earlier TD prediction. |
| Main metric | No finite-sample metric; the formal criterion is `Q_n(x,a) -> Q*(x,a)` for every pair. |
| Probability statement | Convergence with probability 1. |
| Complexity measurement | None; table storage and update cost can be derived but were not benchmarked. |

Any claim about Atari score, wall-clock speed, sample efficiency, memory scaling on real hardware, or safety would come from later work, not this paper.

# Results

## 12) Results and what they actually demonstrate

### Authors' reported results

1. The paper gives a detailed theorem proving almost-sure convergence of tabular Q-learning to the optimal action values under its conditions.
2. It establishes this through the action-replay process and two central lemmas connecting learned Q values to an artificial process that converges toward the real one.
3. It sketches how the argument changes for undiscounted absorbing environments.
4. It sketches the case where multiple Q values are updated per iteration.
5. It explicitly limits the main result to discrete lookup-table representations and one-step updates.

### Tutor interpretation

The result demonstrates correctness in the limit, not usefulness after a practical amount of data. Its power is architectural: a local model-free update can solve an optimal-control fixed point without identifying the full environment model. Its restraint is equally valuable: the theorem makes no claim about approximation, nonstationarity, unsafe exploration, or finite compute.

# What the results demonstrate

- Direct action-value learning can converge without first estimating all rewards and transitions.
- Asynchronous one-entry updates are compatible with global optimality in a finite stationary tabular setting.
- Exploration coverage and learning-rate decay are part of the guarantee, not optional tuning advice.
- The action-selection behavior can generate broad experience while the update targets greedy control.
- A proof can separate stochastic-sampling noise from the Bellman optimality structure.

# What the results do not demonstrate

- No convergence speed or sample-complexity bound is provided.
- No practical exploration strategy is evaluated.
- No neural-network or other function-approximation convergence guarantee is proved.
- No empirical comparison shows that Q-learning is faster, safer, or more sample efficient than model-based control.
- No result covers partial observability, continuous spaces, changing dynamics, multiple learning agents, offline distribution shift, or constrained/safe control.
- No result says a constant learning rate converges exactly.
- No result prevents overestimation caused by maximizing noisy values; [Double Q-learning](https://papers.nips.cc/paper_files/paper/2010/hash/091d584fced301b442654dd8c23b3fc9-Abstract.html) later analyzed that failure mode.

# Assumptions

- State and action sets are finite and represented discretely.
- The state representation makes the controlled process Markov.
- Reward and transition laws are stationary.
- Rewards are bounded.
- The main result uses discounted return with `0 < gamma < 1`.
- Every state-action pair is sampled infinitely often.
- Per-pair learning rates lie in the allowed range and satisfy divergent-sum/square-summable conditions.
- The sampled rewards and transitions provide unbiased information about the stationary process.
- Q values are stored in a lookup table and updated by the specified one-step rule.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

- **State-space explosion:** storage grows as `|X||A|`; continuous or image states cannot be enumerated directly.
- **Partial observability:** aliased observations can violate the Markov assumption and assign one Q entry to situations requiring different actions.
- **Rare states:** “visited infinitely often” is an asymptotic condition and may be operationally impossible or unsafe.
- **Unsafe exploration:** a controller cannot freely try every action in traffic, healthcare, or critical infrastructure.
- **Constant step size:** useful for tracking drift, but outside the exact-convergence theorem.
- **Nonstationarity:** changing demand, hardware, users, or policies invalidate the fixed transition/reward process.
- **Multiple agents:** each learner changes the others' environment, so independent Q-learning generally sees nonstationary dynamics.
- **Function approximation:** shared parameters couple updates across entries; the paper explicitly warns that convergence may fail outside lookup tables.
- **Maximization bias:** noisy estimates can make the maximum systematically optimistic, a later-mapped failure mode [Double Q-learning, NeurIPS 2010](https://papers.nips.cc/paper_files/paper/2010/hash/091d584fced301b442654dd8c23b3fc9-Abstract.html).
- **Finite data:** almost-sure asymptotic convergence supplies no stopping rule or confidence interval.
- **Reward specification:** optimizing a misspecified scalar reward can produce undesirable behavior even if Q estimates converge perfectly.
- **Terminal states:** implementations must define terminal continuation value consistently; the theorem's absorbing extension relies on eventual absorption conditions.

# My understanding

The durable lesson is that Q-learning is a sampled Bellman optimality procedure. The local update is simple because the difficult reasoning is carried by the state representation, coverage process, discounting, and stochastic-approximation schedule. Assessment-specific understanding remains pending until Mihai answers the questions.

# Misconceptions corrected

- **“Model-free means assumption-free.”** It still assumes a Markov, stationary environment and sufficient coverage.
- **“Off-policy means the agent ignores its behavior.”** Behavior determines which evidence exists; the target simply evaluates a different, greedy policy.
- **“The max is the next action actually taken.”** Not necessarily; it is the best currently estimated successor action.
- **“Converges with probability 1 means quickly.”** It is an asymptotic event statement, not a rate.
- **“The proof applies to DQN.”** It assumes a lookup table; DQN required additional engineering and has different theory.
- **“Exploration is solved by the update.”** The theorem requires coverage but does not prescribe or validate a safe exploration algorithm.

# Conclusions and practical implications

## 14) Conclusions and practical implications

**Authors' conclusion:** the restricted one-step tabular Q-learning algorithm converges with probability 1 under reasonable learning-rate and Markov-environment conditions; related absorbing and multi-update variants can be accommodated [paper conclusion, page 286](https://www.gatsby.ucl.ac.uk/~dayan/papers/cjch.pdf#page=8).

**Practical implication:** use tabular Q-learning when the state-action space is genuinely small, the environment is approximately stationary and Markov, exploration can cover the space, and asymptotic simplicity is more important than representation learning. In larger systems, treat the paper as a conceptual baseline: every approximation or deployment addition should be checked against the assumption it breaks.

For intelligent infrastructure, a useful design discipline is to write the MDP and theorem assumptions before choosing the optimizer. If a safe action cannot be explored, state is incomplete, dynamics change daily, or several controllers adapt simultaneously, a plain convergence citation is not a deployment argument.

# Connections

## 15) Connections to previous papers and how the area is evolving

- [[P006 - Lamport Clocks]] studied order and causality among distributed events; P007 studies how an agent values temporally ordered consequences. Both warn against collapsing a sequence into naive arrival/immediate information, but the mathematical objects differ: causal partial order versus discounted Markov return.
- [[P002 - FedAvg]] and [[P003 - FedProx]] optimize supervised objectives from distributed client updates. Q-learning instead learns a control policy from dependent transitions. A future federated-RL lesson must handle both client heterogeneity and policy-induced data distributions.
- [[P001 - Attention Is All You Need]], [[P004 - FlashAttention]], and [[P005 - Mamba]] supply sequence representation and efficient computation ideas that later agents may use, but none repairs Q-learning's exploration, reward, or convergence assumptions by itself.
- [Sutton's TD paper](https://doi.org/10.1007/BF00115009) precedes this work on incremental prediction; Watkins and Dayan apply a greedy TD target to control and prove the tabular limit.
- [Double Q-learning](https://papers.nips.cc/paper_files/paper/2010/hash/091d584fced301b442654dd8c23b3fc9-Abstract.html) later separates action selection from evaluation to reduce maximum-induced overestimation.
- [Deep Q-Networks](https://www.nature.com/articles/nature14236) later combine Q-learning with convolutional function approximation, replay memory, and target networks to learn from pixels on Atari. That 2015 result expands scale and representation, but it is not covered by the 1992 lookup-table proof.

Research evolution therefore moves along several axes: tables to learned representations, asymptotic convergence to finite-sample analysis, single stationary agents to multi-agent/nonstationary systems, unconstrained reward maximization to safe/control-constrained RL, and online interaction to offline and distributed data.

# Compact glossary

## 16) Compact glossary

- **Agent:** decision-maker interacting with an environment.
- **MDP:** state-action transition and reward model satisfying the Markov property.
- **Policy:** rule or distribution for choosing actions.
- **Reward:** immediate scalar feedback.
- **Return:** discounted cumulative future reward.
- **Q value:** expected return for a state-action choice followed by a policy.
- **Q\*:** unique optimal action-value function in the paper's setting.
- **Bellman backup:** recursive update using immediate reward plus successor value.
- **TD error:** sampled target minus current estimate.
- **Model-free:** learns values/policy without first estimating an explicit dynamics model.
- **Off-policy:** learns a target policy from behavior generated by another policy.
- **Exploration:** selecting actions to acquire information or coverage.
- **Almost sure:** with probability 1 in the infinite-sample limit.
- **Absorbing state:** once entered, the process remains there.
- **Action-replay process:** artificial MDP built from experience cards for the proof.

# Open questions

- Which state representation makes a cloud-fog-edge controller approximately Markov?
- How can safety constraints coexist with the theorem's repeated-sampling demand?
- What finite-sample evidence is needed before a learned infrastructure policy is deployed?
- When should a changing system use constant step sizes to track drift rather than seek exact convergence?
- How should distributed agents coordinate so that each does not see the others as uncontrolled nonstationarity?
- Can federated RL share value information without erasing site-specific dynamics or violating privacy?

# Assessment

## 17) Five learning questions of increasing difficulty

1. What does `Q^pi(x,a)` represent, and how is an optimal policy recovered from `Q*`?
2. Why is Q-learning both model-free and off-policy? Identify the behavior choice and the target choice separately.
3. Compute one update for `Q(x,a)=5`, `r=-1`, `gamma=0.8`, `max_b Q(y,b)=6`, and `alpha=0.2`. Interpret the sign of the TD error.
4. State the main convergence conditions. Explain why infinite state-action visitation and a constant learning rate create different problems for the theorem.
5. Three intersections run independent tabular Q-learning while traffic demand and neighboring policies change. Diagnose at least four broken assumptions and propose a defensible redesign or evaluation strategy.

# Applied relevance

## 18) Applied design or reasoning exercise

Design an adaptive traffic-signal controller deployed across edge intersections, a fog coordinator, and a cloud trainer.

Your design must specify:

1. whether the learning problem is one centralized MDP, independent local MDPs, or a multi-agent process;
2. a state representation, action set, transition interval, and reward that balances delay, throughput, pedestrian safety, and emergency-vehicle priority;
3. which component owns the Q representation and how data move among edge, fog, and cloud;
4. a behavior/exploration policy plus a safety mechanism that prevents dangerous actions;
5. choices for `alpha` and `gamma`, including whether exact stationary convergence or nonstationary tracking is the goal;
6. at least three theorem assumptions that fail in the deployment and one mitigation for each;
7. evaluation metrics beyond cumulative reward, including safety violations, worst-case delay, adaptation time, communication, and energy; and
8. an ablation comparing plain tabular Q-learning with one change such as state aggregation, a model-based component, Double Q-learning, or coordinated multi-agent training.

Conclude with a deployment gate: what evidence would be required before the policy controls a real junction rather than a simulator or shadow-mode system?

# Self-assessment

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | confuses reward/value | defines one term | distinguishes reward, return, V, Q | formulates an MDP | audits Markov sufficiency |
| Mechanism | cannot trace update | identifies target | computes update | explains off-policy max | explains proof structure and controls |
| Evidence | treats paper as benchmark | recalls convergence | names assumptions | separates asymptotic from finite-sample | scopes every claim to evidence |
| Critical analysis | repeats claims | names one limit | identifies tabular boundary | diagnoses deployment failures | proposes principled mitigations/tests |
| Applied reasoning | incomplete scenario | lists components | coherent controller | safety and metrics included | justified architecture, ablation, and gate |

Interpretation: `0-5` revisit MDP/value basics; `6-10` emerging understanding; `11-15` operational understanding with gaps; `16-18` strong; `19-20` research-ready reasoning.

> Answer Questions 1-5 and the traffic-control exercise in your own words before requesting explanations. Label major statements as **paper-supported**, **your inference**, or **deployment assumption**. I will score the rubric, correct misconceptions, explain weak points, and update the vault afterward. The answer key remains intentionally unrevealed.

# Flashcards

Add only mature, atomic cards after Mihai completes the assessment.

# Review schedule

- First review: 2026-07-19
- Second review: 2026-07-25
- Third review: 2026-08-17
