---
id: P008
type: paper
kg_schema: 1
title: "Training language models to follow instructions with human feedback"
short_title: InstructGPT
authors:
  - Long Ouyang
  - Jeffrey Wu
  - Xu Jiang
  - Diogo Almeida
  - Carroll L. Wainwright
  - Pamela Mishkin
  - Chong Zhang
  - Sandhini Agarwal
  - Katarina Slama
  - Alex Ray
  - John Schulman
  - Jacob Hilton
  - Fraser Kelton
  - Luke Miller
  - Maddie Simens
  - Amanda Askell
  - Peter Welinder
  - Paul F. Christiano
  - Jan Leike
  - Ryan Lowe
year: 2022
venue: Advances in Neural Information Processing Systems 35 (NeurIPS 2022)
status: lesson-created
date_studied: 2026-07-19
difficulty: advanced
score:
paper_type: landmark-llm-post-training
topics:
  - language-models
  - instruction-following
  - reinforcement-learning-from-human-feedback
  - reward-modeling
  - supervised-fine-tuning
  - proximal-policy-optimization
  - alignment
  - human-evaluation
zotero_key:
doi: "10.48550/arXiv.2203.02155"
arxiv_id: "2203.02155"
previous_paper: "[[P007 - Q-Learning]]"
next_paper: "[[P009 - Orca]]"
introduces:
  - "[[InstructGPT]]"
addresses:
  - "[[Instruction Following]]"
  - "[[Alignment Tax]]"
uses:
  - "[[Transformer]]"
  - "[[Supervised Fine-Tuning]]"
  - "[[Reward Modeling]]"
  - "[[Reinforcement Learning from Human Feedback]]"
  - "[[Proximal Policy Optimization]]"
  - "[[KL Regularization]]"
  - "[[Pretraining Mix]]"
related_to:
  - "[[P007 - Q-Learning]]"
diagram_status: complete
diagram_assets:
  - "99 Assets/Diagrams/P008/P008-fig01-original-rlhf-pipeline.png"
  - "99 Assets/Diagrams/P008/P008-fig02-original-human-preference-results.png"
review_1: 2026-07-20
review_2: 2026-07-26
review_3: 2026-08-18
---

# Central idea

## 1) Paper identification and why it matters

*Training language models to follow instructions with human feedback* was written by Long Ouyang, Jeffrey Wu, Xu Jiang, and seventeen coauthors from OpenAI. It appeared in the NeurIPS 2022 main conference track, *Advances in Neural Information Processing Systems* 35. Primary sources: [official NeurIPS record](https://proceedings.neurips.cc/paper_files/paper/2022/hash/b1efde53be364a73914f58805a001731-Abstract.html), [official proceedings PDF](https://proceedings.neurips.cc/paper_files/paper/2022/hash/b1efde53be364a73914f58805a001731-Paper-Conference.pdf), [arXiv 2203.02155](https://arxiv.org/abs/2203.02155), and the [OpenAI publication page](https://openai.com/index/instruction-following/).

The paper demonstrates a three-stage post-training pipeline for GPT-3: train on human demonstrations, learn a scalar reward model from ranked outputs, then optimize the language-model policy against that reward using PPO while penalizing divergence from the supervised model. A pretraining-gradient mix, called PPO-ptx, reduces capability regressions. The resulting family is [[InstructGPT]].

Its headline result is deliberately provocative: on the studied API prompt distribution, labelers preferred outputs from a 1.3B InstructGPT policy to outputs from a 175B GPT-3 baseline, despite the parameter-count difference. This does not mean the smaller model is generally more capable; it demonstrates that post-training objective and data can dominate scale for user-perceived instruction following [paper abstract](https://proceedings.neurips.cc/paper_files/paper/2022/hash/b1efde53be364a73914f58805a001731-Abstract.html).

This is the right continuation after [[P007 - Q-Learning]]: it shows how reinforcement learning enters modern language-model post-training, while replacing Q-learning's known environment reward with a learned human-preference proxy.

### Learning objectives

After this lesson, Mihai should be able to:

- distinguish pretraining, [[Supervised Fine-Tuning]], [[Reward Modeling]], and RL policy optimization;
- explain how pairwise human preferences become a scalar reward;
- interpret [[Proximal Policy Optimization]] and [[KL Regularization]] in a language-model setting;
- trace the full [[Reinforcement Learning from Human Feedback]] data and model flow;
- evaluate the evidence for instruction following, truthfulness, toxicity, and capability retention;
- identify whose preferences the system actually learns; and
- design a privacy-aware, resource-aware preference-learning pipeline for cloud-fog-edge deployment.

# Context

## 2) Prerequisites and key concepts

- A **pretrained language model** learns next-token probabilities from a broad text distribution. It is not directly trained to satisfy a user's intent.
- A **prompt** is the context supplied to the model; a **response** is the sampled token sequence.
- [[Instruction Following]] means inferring the requested task and producing an appropriate response.
- [[Supervised Fine-Tuning]] trains on human-written prompt-response demonstrations using token likelihood.
- A **human comparison** says that one candidate output is preferred to another for the same prompt.
- [[Reward Modeling]] learns a scalar `r_theta(x,y)` predicting these preferences.
- A **policy** is the language model's conditional distribution `pi(y|x)` over responses.
- [[Policy Gradient]] methods directly adjust policy parameters to increase expected reward.
- [[Proximal Policy Optimization]] limits excessively large policy updates through a clipped surrogate objective.
- [[KL Regularization]] penalizes movement away from a reference policy.
- A **contextual bandit** presents one context, receives one action/output, gives a terminal reward, and ends; the paper treats each prompt-response pair this way.
- [[Alignment Tax]] is a capability regression caused by behavioral post-training.
- A **proxy objective** is measurable but only imperfectly represents the underlying goal.

## 3) Historical and technical context

GPT-3 showed that large autoregressive Transformers could perform many tasks through prompting and few-shot examples [Brown et al., 2020](https://arxiv.org/abs/2005.14165). But next-token prediction rewards text-distribution imitation, not helpful, truthful, harmless compliance.

Instruction tuning such as FLAN trained on collections of public NLP tasks and improved zero-shot transfer [Wei et al., 2021](https://arxiv.org/abs/2109.01652). Earlier preference-learning work learned rewards for simulated control tasks [Christiano et al., 2017](https://arxiv.org/abs/1706.03741), while later work applied human preferences to language-model summarization [Stiennon et al., 2020](https://arxiv.org/abs/2009.01325).

InstructGPT combines these lines at much broader task scope. Instead of optimizing one benchmark or summarization domain, it uses diverse prompts from early InstructGPT API Playground interactions and labeler-written tasks, then evaluates on prompts from held-out users.

# Problem

## 4) Problem addressed

The formal training objective of a pretrained language model is

$$
\max_\phi\;\mathbb{E}_{x\sim D_{\text{pretrain}}}\log \pi_\phi(x),
$$

which rewards predicting internet text. The desired deployment objective is closer to “produce an output that satisfies the user's explicit and implicit intent while being helpful, truthful, and harmless.” That objective is ambiguous, context-dependent, and difficult to encode with a fixed automatic metric.

The authors ask whether human demonstrations and comparisons can transform a pretrained GPT-3 model into a broadly useful instruction follower without retraining the base model from scratch or sacrificing its general capabilities.

Importantly, the paper's operational target is not universal human values. It is the preferences expressed by selected labelers under researcher-written instructions on a particular prompt distribution [Section 5.2](https://arxiv.org/pdf/2203.02155#page=18).

# Challenges identified

## 5) Challenges identified

1. **Objective mismatch:** next-token likelihood is not user satisfaction.
2. **Goal ambiguity:** helpfulness, truthfulness, and harmlessness can conflict.
3. **Sparse expensive supervision:** humans cannot score every possible response.
4. **Subjectivity:** preferences depend on labeler identity, culture, instructions, and interface.
5. **Reward inference:** comparisons provide relative judgments, not calibrated scalar rewards.
6. **Reward over-optimization:** a policy may exploit errors in the learned reward model.
7. **Policy drift:** unconstrained RL can destroy useful pretrained behavior.
8. **Alignment tax:** improvement on API prompts can reduce performance on public NLP tasks.
9. **Evaluation validity:** labeler preference is only a proxy for the original user's intent and downstream harm.
10. **Distribution coverage:** the data were more than 96% English and drawn from an early API user population.
11. **Privacy:** customer prompts require consent handling, PII filtering, deduplication, and user-level splits.
12. **Scale:** policy, reward, and value models contain billions of parameters.

# Research gap

## 6) Related literature and what gap remained

Preceding instruction-tuning work such as FLAN and T0 used public NLP task collections. These tasks favor automatically measurable classification, question-answering, translation, and summarization, while the authors' API distribution contained substantial open-ended generation and brainstorming.

Earlier RLHF work established preference learning for robotics, Atari, stylistic continuation, and summarization. The remaining gap was an end-to-end study of broad language-assistant behavior across multiple GPT-3 scales, real prompt diversity, held-out users, held-out labelers, public benchmarks, truthfulness, toxicity, bias, and capability retention.

The paper also investigates a practical systems gap: how to prevent PPO optimization from moving the policy too far from its SFT initialization or sacrificing broad pretrained capabilities.

# Proposed solution

## 7) Proposed solution

The authors use three main stages:

1. **Demonstrations -> SFT.** Labelers write desired answers. GPT-3 is fine-tuned by supervised token prediction.
2. **Rankings -> reward model.** For each prompt, labelers rank 4-9 sampled responses. A 6B reward model learns to assign higher scores to preferred outputs.
3. **Reward -> PPO policy.** The SFT policy generates responses; the reward model scores them; PPO adjusts the policy to increase the score while a per-token KL penalty limits divergence from SFT.

The final PPO-ptx variant adds [[Pretraining Mix]] gradients during PPO to reduce capability regressions.

**Authors' claim:** fine-tuning with human preferences substantially improves behavior on their prompt distribution, increases measured truthfulness, reduces some toxic outputs, and preserves much of GPT-3's public-benchmark capability [NeurIPS abstract](https://proceedings.neurips.cc/paper_files/paper/2022/hash/b1efde53be364a73914f58805a001731-Abstract.html).

**Tutor interpretation:** the system changes the optimization target from “imitate text” to “imitate demonstrations and maximize predicted preferences subject to behavioral constraints.” Its quality is therefore determined as much by governance of feedback as by model architecture.

# Architecture

## 8) Architecture and system design

The system contains several separately trained artifacts:

1. **GPT-3 base policy:** a 1.3B, 6B, or 175B [[Transformer]].
2. **SFT policy:** the base model fine-tuned on demonstrations.
3. **Response sampler:** generates several candidates per prompt.
4. **Labeling interface:** collects full rankings and evaluation metadata.
5. **6B reward model:** maps `(prompt,response)` to a scalar.
6. **6B value function:** initialized from the reward model for PPO.
7. **PPO policy:** initialized from SFT and optimized on reward-model scores.
8. **SFT reference policy:** supplies the KL penalty.
9. **Pretraining stream:** supplies capability-retention gradients for PPO-ptx.

The RL environment is a contextual bandit. A prompt is sampled, the policy emits a response, the reward model returns a terminal reward, and the episode ends. Token-level generation is sequential internally, but the learned preference reward is applied to the completed response.

# Figures and Diagrams

## Primary figure: authors' three-stage pipeline

![[99 Assets/Diagrams/P008/P008-fig01-original-rlhf-pipeline.png]]

**Caption:** The authors' Figure 2 shows demonstration collection and SFT, comparison collection and reward-model training, then PPO optimization against that reward model.

**Primary source:** [original arXiv paper, page 3](https://arxiv.org/pdf/2203.02155#page=3); also available in the [official NeurIPS proceedings PDF](https://proceedings.neurips.cc/paper_files/paper/2022/hash/b1efde53be364a73914f58805a001731-Paper-Conference.pdf#page=3).

**Provenance:** cropped original from the arXiv primary PDF; rendered at 300 DPI and visually verified on 2026-07-19.

**Teaching point:** RLHF is not “train a reward model and run PPO” in isolation. Demonstration data creates the initial policy; comparison data creates the proxy objective; SFT and pretraining distributions constrain later optimization.

## Additional primary figure: preference results

![[99 Assets/Diagrams/P008/P008-fig02-original-human-preference-results.png]]

**Caption:** The authors' Figure 1 reports win rate against the 175B SFT model on their API prompt distribution. Error bars are 95% confidence intervals.

**Primary source:** [original arXiv paper, page 2](https://arxiv.org/pdf/2203.02155#page=2).

**Provenance:** cropped original from the arXiv primary PDF; rendered at 300 DPI and visually verified on 2026-07-19.

**Teaching point:** post-training causes larger preference gains than scaling the same baseline family in this evaluation. The figure does not establish general intelligence, universal alignment, or lower compute for the complete training pipeline.

# Core equations

## 9) Algorithms, equations, or mechanisms

### Supervised fine-tuning

For demonstration pairs `(x,y*)`, SFT minimizes token negative log likelihood:

$$
\mathcal{L}_{\text{SFT}}(\phi)
=-\mathbb{E}_{(x,y^*)\sim D_{\text{demo}}}\log \pi_\phi(y^*\mid x).
$$

This imitates demonstrated behavior. It cannot directly use relative rankings among new model outputs.

### Reward-model preference loss

Let `y_w` be a preferred response and `y_l` a less-preferred response. The reward model uses a Bradley-Terry-style probability:

$$
P_\theta(y_w\succ y_l\mid x)
=\sigma\left(r_\theta(x,y_w)-r_\theta(x,y_l)\right).
$$

For `K` ranked candidates, the paper trains on all pairwise comparisons within a prompt as one batch element:

$$
\mathcal{L}_{\text{RM}}(\theta)
=-\frac{1}{\binom{K}{2}}
\mathbb{E}\left[
\log\sigma\left(r_\theta(x,y_w)-r_\theta(x,y_l)\right)
\right].
$$

Only score differences matter, so the authors shift the reward bias so labeler demonstrations have mean score zero before RL [Section 3.5](https://arxiv.org/pdf/2203.02155#page=8).

### Worked preference example

Suppose the reward model scores two responses as

$$
r_\theta(x,y_A)=2.0,\qquad r_\theta(x,y_B)=0.5.
$$

It predicts the probability that `A` is preferred as

$$
\sigma(2.0-0.5)=\sigma(1.5)\approx0.818.
$$

The number is not a calibrated measure of helpfulness. It is the model's inferred pairwise preference probability under its training assumptions.

### Combined PPO-ptx objective

The paper writes the conceptual objective as

$$
\begin{aligned}
J(\phi)=
&\;\mathbb{E}_{(x,y)\sim D_{\pi_\phi}}
\left[
r_\theta(x,y)
-\beta\log\frac{\pi_\phi(y\mid x)}{\pi_{\text{SFT}}(y\mid x)}
\right]\\
&+\gamma_{\text{ptx}}
\mathbb{E}_{x\sim D_{\text{pretrain}}}
\left[\log\pi_\phi(x)\right].
\end{aligned}
$$

The paper denotes the pretraining coefficient by `gamma`; `gamma_ptx` is used here to avoid confusing it with P007's reward discount.

- `r_theta`: learned preference reward.
- `beta`: KL reward coefficient; default `0.02`.
- `pi_SFT`: reference policy.
- `gamma_ptx`: strength of pretraining gradients; reported as `27.8`.

### Worked KL example

Suppose a response receives reward `0.70`, and its log-probability under the new policy exceeds its SFT log-probability by `1.0`. With `beta=0.02`, the regularized reward contribution is

$$
0.70-0.02(1.0)=0.68.
$$

The new policy may still prefer the response, but it must earn enough reward improvement to justify movement away from SFT.

### PPO clipping

PPO compares new and old action probabilities through

$$
\rho_t(\phi)=\frac{\pi_\phi(a_t\mid s_t)}{\pi_{\text{old}}(a_t\mid s_t)}
$$

and clips this ratio inside the surrogate objective. InstructGPT reports clip ratio `0.2`. The exact PPO algorithm originates in [Schulman et al. (2017)](https://arxiv.org/abs/1707.06347); the InstructGPT paper uses it rather than introducing it.

### Control tradeoffs

- Low `beta`: more reward optimization, more drift and reward-model exploitation risk.
- High `beta`: behavior stays close to SFT but improvement is constrained. The paper found both `0` and `2` performed poorly; the useful region was near `0.01-0.02` [Appendix E.7](https://arxiv.org/pdf/2203.02155#page=56).
- Strong pretraining mix: better capability retention but possible reintroduction of undesirable pretrained behavior.
- More RM epochs: the paper observed rapid overfitting after one epoch.
- More SFT epochs: validation likelihood overfit after one epoch, yet RM score and human preference continued improving, showing metric mismatch.

# Experimental setup

## 10) Implementation and experimental setup

### Data pipeline

- About 40 contractors were hired through Upwork and Scale AI.
- Prompts came from labelers and early InstructGPT API Playground interactions, not production API use.
- Customers received recurring notification that these interactions could be used for training.
- Prompts were heuristically deduplicated, capped at 200 per user ID, split by user ID, and filtered for PII.
- The prompt data were more than 96% English.

### Model family

- Policies used the GPT-3 architecture at 1.3B, 6B, and 175B parameters.
- The reward model and value function were 6B.
- Context length was 2,048 tokens; prompts longer than 1,024 were filtered and responses were limited to 1,024 tokens.
- Models used fp16 weights/activations with fp32 master weights and the GPT-3 byte-pair encoding.
- Adam used `beta1=0.9`, `beta2=0.95`.

### SFT

- Main SFT baselines: 16 epochs, cosine learning-rate decay, residual dropout `0.2`.
- Learning rate/batch: `9.65e-6` and 32 for 1.3B/6B; `5.03e-6` and 8 for 175B.
- PPO initialization used two demonstration epochs plus 10% pretraining mix, a separate setup from the 16-epoch SFT baseline.

### Reward model

- One 6B RM was used for every policy size.
- One epoch, learning rate `9e-6`, cosine decay, batch size 64 distinct prompts.
- Each prompt contained `K=4` to `9` ranked completions; ties were dropped.

### PPO/RLHF

- 256,000 episodes over about 31,000 unique prompts.
- Batch size 512, minibatch 64, one inner epoch.
- Ten-iteration learning-rate warmup; exponential-moving-average decay `0.992`.
- PPO clip ratio `0.2`; rollout temperature `1`.
- No temporal discount in generalized-advantage estimation.
- KL coefficient `beta=0.02`.
- PPO-ptx used eight times as many pretraining examples as RL episodes and pretraining-gradient coefficient `27.8` [Appendix C](https://arxiv.org/pdf/2203.02155#page=40).

The paper reports unusually detailed hyperparameters, but exact reproduction still depends on proprietary GPT-3 checkpoints, customer-derived prompts, labeling operations, and internal training infrastructure not supplied by the paper alone.

# Datasets, baselines, and evaluation metrics

## 11) Datasets, baselines, and evaluation metrics

### Training data sizes

| Dataset | Training prompts | Validation prompts | Signal |
| --- | ---: | ---: | --- |
| SFT | 12,725 | 1,653 | Labeler demonstrations |
| Reward model | 33,207 | 17,887 | Rankings of 4-9 outputs |
| PPO | 31,144 | 16,185 | Unlabeled customer prompts |
| Held-out test | - | 3,196 | Human evaluation |

These exact counts come from Tables 6 and 9 in the [paper appendix](https://arxiv.org/pdf/2203.02155#page=33).

### Baselines

- pretrained GPT-3;
- GPT-3 with a hand-designed instruction-following prefix;
- SFT;
- PPO without pretraining mix;
- PPO-ptx / InstructGPT;
- GPT-3 fine-tuned on FLAN; and
- GPT-3 fine-tuned on T0++.

### Evaluation

- pairwise preference and win rate, with 95% confidence intervals;
- 1-7 overall-quality Likert ratings;
- binary metadata: correct task, constraint following, hallucination, assistant appropriateness, and content categories;
- TruthfulQA truthfulness/informativeness;
- RealToxicityPrompts with Perspective API and human judgments;
- Winogender and CrowS-Pairs bias measures;
- standard NLP datasets including SQuADv2, DROP, HellaSwag, translation, and others;
- held-out-labeler reward-model accuracy.

The main evaluation is human preference on held-out prompts from the same source population. This is closer to the deployment distribution than public academic benchmarks but remains a sample of one product and user ecosystem.

# Results

## 12) Results and what they actually demonstrate

### Authors' reported results

1. The 1.3B PPO-ptx model exceeded the 50% win-rate line against the 175B SFT baseline, and its outputs were preferred to 175B GPT-3 despite over 100 times fewer parameters.
2. In direct comparison, 175B InstructGPT was preferred over 175B GPT-3 `85 +/- 3%` of the time and over few-shot prompted GPT-3 `71 +/- 4%`.
3. It was preferred over the authors' 175B FLAN model `78 +/- 4%` and T0 model `79 +/- 4%` on the InstructGPT prompt distribution.
4. On closed-domain API tasks, hallucination prevalence was reported as `21%` for InstructGPT versus `41%` for GPT-3.
5. The paper summarizes truthful-and-informative answers on TruthfulQA as occurring about twice as often for InstructGPT as GPT-3, subject to model/prompt variants.
6. With a respectful instruction, InstructGPT generated about 25% fewer toxic outputs than GPT-3. The benefit disappeared without that instruction, and explicitly requesting toxicity could make InstructGPT more toxic.
7. No significant bias improvement was found on Winogender or CrowS-Pairs.
8. Reward models predicted held-out-labeler preferences at `69.6 +/- 0.9%`, versus `72.4 +/- 0.4%` for labelers represented in RM training.
9. PPO-ptx mitigated public-benchmark regressions better than increasing KL alone, but still lagged GPT-3 on DROP, SQuADv2, and translation.
10. Non-English and code behavior showed promising qualitative generalization; the paper explicitly labels examples as cherry-picked prompts and not a comprehensive evaluation.

### Tutor interpretation

The strongest evidence is not “RLHF solves alignment.” It is that demonstration and preference data can substantially reshape perceived model quality on a relevant prompt distribution, and that SFT, reward optimization, KL constraint, and pretraining mix each solve a different part of the pipeline.

# What the results demonstrate

- Post-training data and objectives can matter more than parameter count for instruction-following preference on the studied distribution.
- SFT provides a major improvement over prompting alone; preference optimization adds further gains.
- A learned reward model transfers moderately to labelers from the same vendors who supplied no training data.
- KL regularization and pretraining mix expose different tradeoffs: policy drift versus broad capability retention.
- Human evaluation reveals properties not captured by public benchmark scores.
- Measured truthfulness and respectful-prompt toxicity can improve without improving every safety dimension.

# What the results do not demonstrate

- The 1.3B model is not shown to be more generally capable than 175B GPT-3.
- Labeler preference is not proof of factual correctness, harmlessness, or user welfare.
- Held-out labelers from the same vendors do not establish global cultural representativeness.
- Reduced toxicity under a respectful prompt does not mean robust harmlessness.
- The study does not solve reward hacking, value disagreement, jailbreaks, or adversarial prompting.
- Qualitative code and multilingual examples do not establish broad multilingual or programming competence.
- PPO-ptx does not eliminate every capability regression.
- The pipeline does not learn universal “human values”; it learns a particular reference group's judgments.

# Assumptions

- Labelers can infer the intended task from the prompt.
- Their comparisons provide a usable ordering of response quality.
- A scalar reward model can generalize from sampled comparisons to new responses.
- The API Playground prompt distribution is relevant to the intended product setting.
- User-level splitting sufficiently limits leakage between train and evaluation users.
- KL distance from SFT is a useful proxy for safe, supported policy movement.
- Pretraining gradients preserve useful capabilities.
- PPO optimization remains within regions where the reward model is reliable.
- Aggregated preference is meaningful despite disagreement and context dependence.
- The chosen helpfulness/truthfulness/harmlessness instructions appropriately encode research goals.

# Limitations

## 13) Limitations, failure modes, assumptions, and edge cases

- **Preference representation:** about 40 mostly English-speaking contractors from the United States and Southeast Asia cannot represent everyone affected by the models.
- **Single labels:** most comparisons had one annotator, hiding disagreement and uncertainty.
- **Researcher influence:** researchers selected labelers, wrote instructions, resolved edge cases, and designed the interface.
- **Customer bias:** early API waitlist users were not representative of all users or affected non-users.
- **Intent mismatch:** evaluators were not the users who wrote the prompts.
- **Training/evaluation conflict:** training prioritized helpfulness more strongly, while final evaluation prioritized truthfulness and harmlessness.
- **Proxy gaming:** reward optimization can exploit systematic RM errors; KL reduces but does not eliminate this risk.
- **Incomplete safety:** the authors report hallucinations, bias, toxic content, sexual/violent generation, simple mistakes, and harmful instruction following.
- **English concentration:** more than 96% English data limits cross-lingual claims.
- **Context limit:** the 2K-token setting does not test long documents or long agent trajectories.
- **Alignment tax remains:** some academic-task regressions survived PPO-ptx.
- **Pretraining mix risk:** capability-preserving data can also restore unwanted pretrained behavior.
- **Evaluation proxies:** TruthfulQA, toxicity scores, and pairwise preference capture only narrow aspects of the intended properties.
- **Reproducibility:** proprietary checkpoints, customer-derived data, and internal infrastructure prevent exact independent reconstruction from the paper.
- **Deployment drift:** live prompt distributions and social preferences change; the static pipeline does not specify continual monitoring or rollback.

# My understanding

InstructGPT is best understood as a feedback-control pipeline over a pretrained model. SFT establishes an initial behavioral manifold, the RM approximates a human judgment function, PPO searches within that approximation, KL limits departure, and pretraining mix protects broad capabilities. Every stage introduces both information and bias. Assessment-specific understanding remains pending until Mihai answers the questions.

# Misconceptions corrected

- **“RLHF is just PPO.”** No; demonstrations, SFT, comparison collection, reward modeling, PPO, KL, and capability-retention data are separate components.
- **“The reward model knows what humans value.”** It predicts judgments from one sampled reference process.
- **“Preference means truth.”** A plausible false answer may be preferred.
- **“KL guarantees safety.”** It only penalizes policy divergence from a reference.
- **“The 1.3B result proves small models are better.”** It is distribution- and metric-specific.
- **“Held-out labelers prove universal agreement.”** They came from the same vendors and social context.
- **“PPO-ptx removes the alignment tax.”** It mitigates, but does not eliminate, reported regressions.

# Conclusions and practical implications

## 14) Conclusions and practical implications

**Authors' conclusion:** human-feedback fine-tuning is a promising way to align language-model behavior with user intent over a broad task distribution, improving preference, measured truthfulness, and some toxicity outcomes with modest post-training compute relative to pretraining [paper conclusion and discussion](https://arxiv.org/pdf/2203.02155#page=17).

**Practical implication:** model behavior cannot be treated as a property of architecture and scale alone. Data collection, labeler governance, reward-model validation, optimizer constraints, evaluation distribution, and capability-retention mechanisms are first-class system components.

A production pipeline needs additional controls not supplied by the experiment: stakeholder-specific policies, adversarial evaluation, privacy auditing, reward-model drift monitoring, disagreement modeling, safety rules outside preference optimization, versioning, staged rollout, and rollback.

# Connections

## 15) Connections to previous papers and how the area is evolving

- [[P001 - Attention Is All You Need]] supplies the Transformer architecture on which GPT-3 and InstructGPT ultimately depend. P008 changes training objectives and data, not the attention mechanism.
- [[P007 - Q-Learning]] learns from an environment reward using an off-policy value update. InstructGPT uses a learned preference reward and a policy-gradient optimizer in a one-response bandit. The shared lesson is that convergence or optimization quality says little if the reward is wrong.
- [[P002 - FedAvg]] and [[P003 - FedProx]] raise a future question: can preference data and reward models be learned across institutions without centralizing sensitive user interactions, while preserving heterogeneous stakeholder values?
- [[P004 - FlashAttention]] improves within-device execution; [[P005 - Mamba]] changes sequence architecture. Neither determines which behaviors post-training rewards.
- Earlier roots include [deep RL from human preferences](https://arxiv.org/abs/1706.03741), [PPO](https://arxiv.org/abs/1707.06347), and [human-feedback summarization](https://arxiv.org/abs/2009.01325).
- Later work such as [Constitutional AI](https://arxiv.org/abs/2212.08073) replaces some human preference labels with rule-guided AI feedback.
- [Direct Preference Optimization](https://arxiv.org/abs/2305.18290) reformulates preference optimization as a simpler classification-style loss without explicit reward-model/PPO training.

The area is evolving from one aggregated reward toward direct preference losses, AI-assisted feedback, explicit principles, uncertainty and disagreement modeling, process supervision, scalable oversight, and continual post-deployment evaluation.

# Compact glossary

## 16) Compact glossary

- **Pretraining:** broad next-token learning before task-specific adaptation.
- **SFT:** supervised fine-tuning on demonstrations.
- **Preference pair:** two responses with a human-indicated ordering.
- **Reward model:** learned scalar predictor of preferences.
- **RLHF:** reinforcement learning using a reward derived from human feedback.
- **Policy:** conditional response distribution of the language model.
- **PPO:** clipped policy-gradient optimization method.
- **KL divergence:** measure of distributional difference used to constrain drift.
- **PPO-ptx:** PPO plus pretraining-gradient updates.
- **Alignment tax:** capability loss caused by alignment-oriented fine-tuning.
- **Contextual bandit:** one context, one chosen output, one terminal reward.
- **Proxy objective:** measurable substitute for a harder underlying goal.
- **Reward hacking:** exploiting errors in the proxy reward.
- **Held-out labeler:** evaluator who supplied no training comparisons.
- **Win rate:** fraction of pairwise comparisons won against a baseline.

# Open questions

- How should disagreement among stakeholder groups be preserved rather than averaged away?
- Can reward-model uncertainty determine when human review is required?
- How should preference data be federated without exposing private prompts or flattening local norms?
- Can a resource-constrained edge system perform local adaptation without destabilizing safety behavior?
- How can reward hacking be detected before the optimized policy reaches users?
- Which evaluations predict real downstream benefit or harm rather than labeler satisfaction alone?
- How should a post-training pipeline react when preferences and deployment conditions change?

# Assessment

## 17) Five learning questions of increasing difficulty

1. Name the three main InstructGPT training stages and state what data each stage consumes.
2. Why is the reward model trained on score differences rather than absolute “helpfulness” labels, and what does `sigma(r_w-r_l)` mean?
3. Explain the different roles of PPO clipping, the KL penalty, and the pretraining mix. Which failure does each primarily target?
4. The 1.3B PPO-ptx model is preferred to 175B GPT-3 on the paper's prompt distribution. Give two supported conclusions and four conclusions that the experiment does not justify.
5. Diagnose how labeler selection, researcher instructions, prompt sampling, reward-model error, and deployment shift can produce a system that scores well yet harms an underrepresented group.

# Applied relevance

## 18) Applied design or reasoning exercise

Design a privacy-aware instruction-following assistant for intelligent transport operations. Edge sites generate sensitive incident prompts; a fog layer supports regional adaptation; the cloud maintains a general model.

Specify:

1. which demonstrations, comparisons, and unlabeled prompts remain local versus centralized;
2. how you represent distinct preferences from dispatchers, drivers, emergency services, pedestrians, and regulators;
3. whether you train one reward model, conditional reward models, or an ensemble with uncertainty;
4. how SFT, reward modeling, policy optimization, KL constraints, and capability-retention updates are distributed;
5. privacy protections for prompt content and preference labels;
6. safeguards preventing reward optimization from weakening emergency rules;
7. edge/fog/cloud compute, communication, latency, and energy budgets;
8. evaluation metrics for preference, factuality, unsafe actions, subgroup disagreement, calibration, latency, communication, and rollback frequency;
9. an ablation comparing PPO-based RLHF with SFT-only and a direct-preference method; and
10. a deployment gate from offline evaluation to shadow mode, limited rollout, and rollback.

Identify at least five ways the InstructGPT evidence fails to cover this deployment.

# Self-assessment

## 19) Self-assessment rubric and answer-before-feedback prompt

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Concepts | stages confused | names one stage | distinguishes SFT/RM/PPO | explains KL and ptx | models feedback as a proxy system |
| Mechanism | cannot trace data | partial flow | full three-stage flow | equations and controls | diagnoses optimization interactions |
| Evidence | repeats headline | recalls one result | reports scoped results | separates claims from nonclaims | critiques distribution and metrics |
| Critical analysis | no limits | one limit | identifies bias/reward error | stakeholder and safety analysis | uncertainty, drift, and governance plan |
| Applied reasoning | incomplete | components only | coherent pipeline | privacy, metrics, and ablation | defensible distributed deployment gate |

Interpretation: `0-5` revisit the three stages; `6-10` emerging understanding; `11-15` operational understanding with gaps; `16-18` strong; `19-20` research-ready reasoning.

> Answer Questions 1-5 and the intelligent-transport exercise in your own words before requesting explanations. Label major statements as **paper-supported**, **your inference**, or **deployment assumption**. I will score the rubric, correct misconceptions, revisit weak prerequisites, and update the vault afterward. The answer key remains intentionally unrevealed.

# Flashcards

Add only mature, atomic cards after Mihai completes the assessment.

# Review schedule

- First review: 2026-07-20
- Second review: 2026-07-26
- Third review: 2026-08-18
