---
type: daily-lesson
paper: "[[P006 - Lamport Clocks]]"
date: 2026-07-18
daily_slot: bonus
delivery_mode: on-demand-bonus
assessment_status: pending
---

# Daily ML Paper Learning - Lamport Clocks

## 1) Paper identification and why it matters

**Paper:** *Time, Clocks, and the Ordering of Events in a Distributed System*

**Author:** Leslie Lamport

**Venue/year:** *Communications of the ACM*, Volume 21, Number 7, July 1978, pages 558-565

**Primary sources:** [ACM DOI record](https://doi.org/10.1145/359545.359563), [author's publication page](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/), and [original eight-page paper PDF](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf).

This paper gives distributed systems a precise replacement for the phrase “event A happened before event B.” When processes are separated and communicate through delayed messages, the execution does not necessarily contain one meaningful global sequence. It contains a **causal partial order**: some events must be ordered because information can flow from one to the other, while other events are concurrent.

Lamport then constructs scalar logical clocks satisfying

$$
a\rightarrow b\implies C(a)<C(b),
$$

and shows how to extend causal order into a deterministic total order for distributed synchronization and replicated state-machine execution [original paper, pages 559-562](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=2).

The work later received the 2000 PODC Influential Paper Award, now the Dijkstra Prize, and a 2007 ACM SIGOPS Hall of Fame Award [author's publication page](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/).

Why it is next in the curriculum: P004 and P005 studied computation inside one model/accelerator. P006 moves outward to the distributed system containing many machines. It also fulfills the curriculum's pre-2000 foundational-paper target and supplies prerequisites for snapshots, consensus, replicated logs, and fault-tolerant ML infrastructure.

### Learning objectives

By the end, you should be able to:

1. define happened-before from local order, messages, and transitivity;
2. distinguish causal partial order, concurrency, logical time, physical time, and total order;
3. execute Lamport's clock rules on a message trace;
4. explain why the clock condition has no converse;
5. derive a total order from `(timestamp, process identity)`;
6. trace the paper's distributed mutual-exclusion and state-machine constructions;
7. identify the failure and timing assumptions hidden by a clean logical-clock explanation; and
8. design causality metadata for a cloud-fog-edge intelligent-infrastructure pipeline.

## 2) Prerequisites and key concepts

**Process.** A sequential participant with its own locally ordered events. It may be a server, fog node, sensor controller, training worker, or software component.

**Event.** A chosen unit of local state transition: a computation, message send, message receipt, or application action. The chosen granularity matters.

**Message.** Information sent from one process to another. A send event precedes receipt of that same message.

**Partial order.** A relation that need not compare every pair of elements. In this paper the relation is strict: it is transitive and irreflexive.

**Total order.** A relation that compares every distinct pair. Any total order over concurrent events necessarily adds an arbitrary choice not forced by causality.

**Causality.** Event `a` may causally affect `b` if information can travel from `a` to `b` through local execution and messages.

**Concurrency.** Events are concurrent when neither can causally affect the other in the observed execution. Concurrent does not mean “occurred at exactly the same physical instant.”

**Logical clock.** A counter representing order constraints, not seconds or UTC time.

**Physical clock.** A clock intended to approximate physical time. It has offset, drift, synchronization, and message-delay errors.

**Mutual exclusion.** A safety requirement that no two processes use one exclusive resource at the same time, usually accompanied by progress and fairness requirements.

**Deterministic state machine.** A transition function that produces the same next state from the same current state and command. Replicas remain aligned if they execute the same command sequence.

## 3) Historical and technical context

In the 1970s, interconnected machines such as those on the ARPANET made it impossible to treat a computer system as one processor with one reliable sequence of events. Communication delay could be comparable to local processing time, message arrivals could be unpredictable, and physical clocks could disagree.

Lamport credits Johnson and Thomas's work on duplicate databases with the idea of message timestamps. His key reframing, influenced by the space-time viewpoint of special relativity, was that distributed executions possess an invariant **causal partial order**, while a global total order is an additional coordinate system chosen by an algorithm [author's retrospective](https://www.microsoft.com/en-us/research/publication/time-clocks-ordering-events-distributed-system/).

The paper is often summarized as “the Lamport timestamp paper,” but its scope is wider:

- formalize distributed causality;
- construct logical clocks;
- extend causality to total order;
- solve distributed mutual exclusion;
- explain deterministic distributed state-machine execution;
- show why a single failure blocks that simple construction; and
- analyze conditions for synchronized physical clocks.

## 4) Problem addressed

Suppose process `P` performs event `p`, process `Q` performs event `q`, and their physical clocks or diagram positions suggest that `q` happened first. What operational fact makes that order meaningful?

Lamport's answer is: only an information path. If no chain of local events and messages connects them, the distributed system cannot observe which “really” occurred first, and its correctness specification should not depend on that unobservable fact.

The paper therefore addresses five nested problems:

1. Define observable causal order without physical clocks.
2. Assign timestamps that respect this order.
3. Turn partial order into a deterministic total order when an application requires one.
4. Use the order to coordinate replicated processes.
5. Introduce physical clocks only when external real-time order must be respected.

## 5) Challenges identified

1. **No shared observer:** each process sees only its own events and received messages.
2. **Unpredictable delay:** receive order at one node may disagree with causal request order.
3. **True concurrency:** some event pairs have no causal relation to discover.
4. **Clock skew and drift:** physical clocks do not advance at identical rates.
5. **Arbitrary totalization:** applications may need one order even where causality supplies none.
6. **Out-of-band causality:** a phone call or human action may connect system requests without generating a system message.
7. **Failure ambiguity:** without physical time, a failed process is indistinguishable from one that is merely silent.
8. **Global participation:** the paper's simple synchronization construction requires every process to learn every command.

## 6) Related literature and what gap remained

Timestamped messages existed before this work, particularly in duplicate-database algorithms. Mutual exclusion and sequential state machines were also established concepts. What remained unclear was the common foundation connecting them.

Lamport's gap-closing contribution was to show that:

- causality defines an invariant strict partial order;
- counters can preserve that order without measuring time;
- any causal partial order can be extended to a total order;
- a shared total command order lets independent deterministic replicas simulate one state machine; and
- real physical time is required only when the system must capture causal relationships outside its own message history.

This separation between **ordering required by evidence** and **ordering chosen for coordination** became a core distributed-systems reasoning pattern.

## 7) Proposed solution

The paper's solution has five layers.

### A. Happened-before relation

Define causal order from same-process precedence, message send/receive edges, and transitive closure.

### B. Logical-clock condition

Assign event timestamps so every causal edge points from a smaller timestamp to a larger one.

### C. Total ordering

Order events lexicographically using logical timestamp and a fixed process ordering. This total order extends causal order.

### D. Distributed synchronization

Broadcast timestamped operations, maintain identically ordered queues, and execute commands only after every earlier possible operation is known.

### E. Physical-clock specialization

When users can create causal chains outside the distributed system, synchronize physical clocks under explicit drift and message-delay assumptions so system order agrees with the wider physical execution.

## 8) Architecture and system design

![[99 Assets/Diagrams/P006/P006-fig01-original-space-time-and-logical-clocks.png]]

**Provenance:** cropped original Figures 1 and 2, rendered and visually verified from [page 559 of the original paper](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=2).

### Reading Figure 1

- Vertical lines are processes `P`, `Q`, and `R`.
- Dots are events.
- Wavy directed lines are messages.
- Time is drawn upward, but this physical-looking vertical placement is not the formal order.
- `a -> b` holds when a path can move forward along process lines and message arrows from `a` to `b`.

For example, the paper notes that `p1 -> r4` because a forward causal path exists. It also identifies `p3` and `q3` as concurrent even though the drawing places one slightly above the other.

### Reading Figure 2

The dashed lines connect equal logical-clock ticks. They form one logical coordinate system consistent with message causality. The paper's Figure 3 redraws the same execution with straight tick lines, emphasizing that multiple geometric representations can describe the same causal events.

### System components

Each process maintains:

- a local logical-clock register;
- message send/receive code that propagates timestamps;
- for mutual exclusion, a local queue of timestamped requests; and
- for the generalized construction, a deterministic state-machine replica.

There is no central clock or central queue. Consistency arises because all processes apply the same ordering rule to the same learned commands.

## 9) Algorithms, equations, or mechanisms

### 9.1 Happened-before

The relation `->` is the smallest relation satisfying:

$$
\text{same process: }a<_{P_i}b\implies a\rightarrow b,
$$

$$
\text{message: }\operatorname{send}(m)\rightarrow\operatorname{receive}(m),
$$

$$
\text{transitivity: }a\rightarrow b\land b\rightarrow c\implies a\rightarrow c.
$$

Events `a` and `b` are concurrent when

$$
a\nrightarrow b\quad\text{and}\quad b\nrightarrow a.
$$

The relation is irreflexive: no meaningful event happens before itself [definition on page 559](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=2).

### 9.2 Clock condition

The required correctness condition is

$$
a\rightarrow b\implies C(a)<C(b).
$$

The converse does **not** hold. `C(a)<C(b)` may simply be the arbitrary scalar order assigned to concurrent events. A Lamport clock is therefore causality-preserving but not causality-reconstructing.

### 9.3 Implementation rules

The paper states:

- **IR1:** each process advances its clock between successive local events;
- **IR2a:** each sent message includes the sender's timestamp; and
- **IR2b:** before recording a receive event, the receiver moves its clock beyond both its current value and the received timestamp [page 560](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=3).

A common integer implementation is:

```text
before local or send event:
    L_i = L_i + 1

send message m:
    attach timestamp L_i

receive message with timestamp T_m:
    L_i = max(L_i, T_m) + 1
```

### 9.4 Worked trace

Start with clocks `P=Q=R=0`:

| Step | Event | Update | Timestamp |
| --- | --- | --- | ---: |
| 1 | `P` performs local event `a` | `P=1` | 1 |
| 2 | `Q` performs local event `b` | `Q=1` | 1 |
| 3 | `P` sends `m` to `Q` | `P=2`; attach 2 | 2 |
| 4 | `Q` receives `m` | `Q=max(1,2)+1` | 3 |
| 5 | `Q` sends `n` to `R` | `Q=4`; attach 4 | 4 |
| 6 | `R` performs local event `c` | `R=1` | 1 |
| 7 | `R` receives `n` | `R=max(1,4)+1` | 5 |

The causal chain has increasing timestamps:

$$
\operatorname{send}_P(m)\rightarrow\operatorname{receive}_Q(m)
\rightarrow\operatorname{send}_Q(n)\rightarrow\operatorname{receive}_R(n),
$$

with `2 < 3 < 4 < 5`.

Events `a` and `b` are concurrent and both receive timestamp 1. A total order must use a tie-breaker, such as process identity, but that tie-breaker does not turn concurrency into causality.

### 9.5 Total order

For event `a` at process `P_i`, define key

$$
K(a)=(C(a),i).
$$

Compare keys lexicographically. If timestamps differ, the smaller timestamp comes first. If equal, a fixed process order breaks the tie. Because the clock condition holds, this total order never reverses a happened-before edge. Different valid clocks or tie-breakers can produce different total orders over concurrent events [page 561](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=4).

### 9.6 Distributed mutual exclusion

To request a resource, process `P_i`:

1. broadcasts a timestamped request;
2. puts it in its local ordered queue;
3. receives acknowledgments and other requests;
4. enters only when its request is first in its queue and it has received from every process a message timestamped later than its request; and
5. broadcasts a release afterward.

Under the paper's assumptions, this satisfies:

- only one process holds the resource;
- causally ordered requests are granted in that order; and
- every request is eventually granted if holders eventually release [pages 561-562](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=4).

The basic request/acknowledgment/release pattern uses approximately `3(N-1)` messages per successful critical-section use. This is a derived complexity observation, not an experimental result in the paper.

### 9.7 State-machine execution

Let commands be `C`, states be `S`, and deterministic transition function be

$$
e:C\times S\rightarrow S.
$$

If every replica begins in the same state and applies the same timestamp-ordered commands, every replica follows the same state sequence. This is the conceptual core of [[State Machine Replication]].

### 9.8 Physical-clock result

The final part assumes bounded clock-rate error, a strongly connected communication graph, regular messages, and bounded unpredictable message delay. In the paper's notation, the derived synchronization error is approximately proportional to

$$
\epsilon\approx d(2\kappa\tau+\xi),
$$

where `d` is communication-graph diameter, `kappa` bounds clock-rate error, `tau` bounds the interval between suitable messages, and `xi` bounds unpredictable delay. This is a physical-clock theorem under stated assumptions, not a property of scalar logical clocks [pages 563-564](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=6).

## 10) Implementation and experimental setup

This is a theoretical algorithms paper. It reports no software implementation, cluster configuration, dataset, benchmark suite, runtime measurement, or statistical experiment.

Its evaluation model is an abstract distributed execution with:

- a fixed set of sequential processes;
- send and receive events;
- non-negligible message delays;
- local logical-clock registers;
- for the mutual-exclusion example, pairwise direct communication, reliable eventual delivery, and FIFO delivery between each process pair; and
- initially, no process or communication failures.

The physical-clock section adds a strongly connected communication graph, graph diameter, bounded drift, regular message exchange, and bounded unpredictable delay.

The “implementation” evidence consists of constructive algorithms and proofs that the rules satisfy their specifications.

## 11) Datasets, baselines, and evaluation metrics

There are no datasets or empirical baselines. Replacing them are formal objects and proof obligations:

| Role normally played in an empirical paper | Lamport paper equivalent |
| --- | --- |
| Dataset | A distributed event/message trace |
| Input configuration | Processes, message edges, local orders, communication graph |
| Baseline | Uncoordinated or arrival-order scheduling; unsynchronized clocks |
| Correctness metric | Clock condition and preservation of causal order |
| Safety metric | At most one process holds the shared resource |
| Fairness/order metric | Causally earlier requests are not overtaken |
| Liveness condition | Every request eventually succeeds under explicit assumptions |
| Physical-time metric | Maximum clock separation `epsilon` |

An arrival-order coordinator is discussed as an inadequate strategy: a causally later request can arrive first because network delays differ [page 561](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=4).

## 12) Results and what they actually demonstrate

### Formal result 1: happened-before is a strict partial order

Local sequence edges, message edges, and transitivity define causal reachability. Concurrent events remain incomparable.

### Formal result 2: IR1 and IR2 satisfy the clock condition

Every same-process edge advances the clock, every message crosses to a larger timestamp, and transitivity preserves the inequality along a causal path.

### Formal result 3: logical clocks enable a causal-consistent total order

Sorting by logical time and process tie-breaker orders every event without reversing causal precedence. The order among concurrent events remains non-unique and partly arbitrary.

### Constructive result 4: total order solves the stated synchronization problem

The mutual-exclusion request queues satisfy the paper's safety, causal-order, and conditional liveness properties under reliable FIFO all-to-all communication and no failures.

### Constructive result 5: ordered commands implement a distributed state machine

Independent deterministic replicas remain aligned when all execute the same command sequence.

### Formal result 6: physical clocks can be bounded under timing assumptions

The paper derives a synchronization-error bound from oscillator drift, message frequency, communication diameter, and unpredictable delay.

### What the evidence strongly demonstrates

- Distributed executions naturally contain partial, not necessarily total, order.
- Causal order can be represented without synchronized wall clocks.
- A scalar counter is enough to preserve causality in the forward direction.
- Consistent total order can coordinate deterministic replicas.
- Timing assumptions enter explicitly when failures or external physical order matter.

### What it does not demonstrate

- Logical timestamps do not reveal whether `a -> b` merely from `C(a)<C(b)`.
- The mutual-exclusion construction is not fault tolerant.
- No performance, scalability, energy, or network-cost benchmark is reported.
- Total ordering does not discover a unique “true” order for concurrent events.
- Physical-clock results do not eliminate uncertainty when the required bounds fail.
- The paper does not solve Byzantine behavior, dynamic membership, partitions, or consensus under failures.

## 13) Limitations, failure modes, assumptions, and edge cases

### One-way causal information

Lamport timestamps satisfy `a -> b` implies `C(a)<C(b)`, but not the converse. Scalar clocks cannot distinguish causal precedence from arbitrary ordering of concurrent events.

### Out-of-band causality

The paper's memorable example has a user issue request A, telephone a friend, and cause request B at another site. Because the telephone call is outside the computer system, B may receive a smaller logical timestamp. No algorithm can preserve causal information it never observes. The dependency must be passed explicitly or captured through sufficiently synchronized physical clocks [page 562](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=5).

### Failure blocks progress

The state-machine and mutual-exclusion constructions require active participation from every process. One failed or unreachable node can halt progress. Logical time alone cannot distinguish a crash from an indefinitely slow process.

### Strong communication assumptions

The simplified mutual-exclusion proof assumes eventual delivery, FIFO pairwise delivery, full connectivity, fixed membership, and nonfaulty processes. Sequence numbers and acknowledgment protocols can relax some delivery assumptions, but not the fundamental all-participant dependency.

### Arbitrary ordering and fairness

Process-ID tie-breaking is deterministic but not inherently fair. The paper notes that different tie-breaking policies can be used. Causal consistency and fairness are separate properties.

### Event granularity

Whether “receive” means an interrupt bit being set or an application handler running changes the local event order. Implementations must define events precisely.

### Modern engineering edge cases

- persistent clock values across restart;
- counter overflow;
- duplicated messages;
- process-ID reuse;
- dynamic membership;
- malicious timestamps;
- clock rollback in virtual machines;
- batching several application actions into one event; and
- privacy leakage from causal metadata.

These are not addressed by the 1978 paper.

## 14) Conclusions and practical implications

**Author's conclusion:** event order in a distributed system is fundamentally a partial order, and recognizing this clarifies synchronization independently of the mechanisms used to implement it [conclusion, page 564](https://www.microsoft.com/en-us/research/wp-content/uploads/2016/12/Time-Clocks-and-the-Ordering-of-Events-in-a-Distributed-System.pdf#page=7).

**Practical interpretation:** before assigning a timestamp field, decide what question it must answer:

- causal dependency;
- deterministic arbitration;
- physical recency;
- deadline or lease expiration;
- replay order; or
- fault detection.

One timestamp rarely answers all of them. Lamport clocks are appropriate for causal-consistent ordering and deterministic tie-breaking. Physical clocks are needed for real-time deadlines and external temporal semantics. Vector-style clocks are needed when exact concurrency detection matters.

## 15) Connections to previous papers and how the area is evolving

### P002 - FedAvg

Federated clients produce updates concurrently. A server's receive order is influenced by network and compute delay, not only by when training began. Logical rounds impose coordination order but do not represent every causal dependency between client states.

### P003 - FedProx

FedProx treats variable local progress and partial participation as systems heterogeneity. Lamport's framework explains why “client A finished before B” is ambiguous unless the system defines which events and messages establish that order.

### P004 - FlashAttention and P005 - Mamba

Those papers optimize computation and memory within an accelerator. Lamport operates at a different layer: coordination among independently progressing machines. A fast model kernel does not solve cross-node causality, ordering, or failure detection.

### Later evolution

- [Chandy-Lamport distributed snapshots](https://doi.org/10.1145/214451.214456) use causal message structure to record a consistent global state without stopping the system.
- Vector-clock work by Fidge and Mattern strengthens timestamps so causal order can be reconstructed, at the cost of metadata growing with participants.
- [FLP](https://doi.org/10.1145/3149.214121) formalizes limits on deterministic consensus with even one crash in a fully asynchronous system.
- [Paxos](https://doi.org/10.1145/279227.279229) supplies fault-tolerant agreement for replicated state-machine commands.
- Modern systems combine logical and physical time, as in hybrid logical clocks and bounded-uncertainty services such as TrueTime.

No prior assessment responses are stored in the vault, so this lesson deliberately revisits the difference between an implication and its converse, explicit assumptions, and system-layer boundaries.

## 16) Compact glossary

- **Event:** selected local state transition.
- **Process:** sequential participant in the distributed execution.
- **Happened-before:** causal reachability relation generated by local and message order.
- **Concurrent events:** neither happened before the other.
- **Partial order:** relation that may leave some pairs incomparable.
- **Total order:** relation comparing every pair.
- **Logical time:** ordering coordinate not intended to measure seconds.
- **Lamport clock:** scalar timestamp preserving causal precedence.
- **Clock condition:** `a -> b` implies `C(a)<C(b)`.
- **Tie-breaker:** deterministic rule ordering equal logical timestamps.
- **Mutual exclusion:** at most one process uses an exclusive resource.
- **State machine replication:** replicas execute the same deterministic commands in the same order.
- **Clock drift:** physical clock rate differs from ideal time.
- **Clock skew:** readings of two physical clocks differ.
- **Out-of-band causality:** dependency created outside observed system messages.

## 17) Five learning questions of increasing difficulty

1. **Recall:** What are the three clauses defining happened-before, and when are two events concurrent?
2. **Logic:** Why does `a -> b` imply `C(a)<C(b)`, while `C(a)<C(b)` does not imply `a -> b`?
3. **Execution:** Starting with `P=2` and `Q=5`, process P sends a message after one local event; Q performs two local events and then receives it. Compute every timestamp using the standard integer rules.
4. **Correctness:** Explain why Lamport's mutual-exclusion process must receive a message timestamped later than its request from every other process before entering. Construct a counterexample if this condition is removed.
5. **Design judgment:** Compare Lamport clocks, vector clocks, synchronized physical clocks, and hybrid logical clocks for causality detection, metadata cost, physical-time interpretation, failure behavior, and suitability for a cloud-fog-edge event platform.

## 18) Applied design or reasoning exercise

Design the event-ordering layer for an intelligent transport system:

- cameras and road sensors emit observations at the edge;
- fog nodes aggregate incidents and run Mamba-based sequence inference;
- cloud services maintain an audit log and retrain a global model;
- ambulances and operators can create dependencies through radio or telephone calls outside the data network;
- nodes can be offline for hours and later upload buffered events; and
- municipalities conduct federated learning rounds with asynchronous completion.

Specify:

1. what counts as an event at each layer;
2. which messages create happened-before edges;
3. where scalar Lamport clocks are sufficient;
4. where exact concurrency detection needs vector-style metadata;
5. where physical timestamps remain necessary for legal or safety deadlines;
6. how out-of-band emergency actions enter the causal record;
7. how restart, process identity, counter persistence, and offline uploads are handled;
8. what total order is used for the audit log and which parts of it are arbitrary; and
9. why logical timestamps must not be used alone to declare a federated client failed.

Include one six-event trace and identify every causal and concurrent pair you can justify.

## 19) Self-assessment rubric and answer-before-feedback prompt

Score each dimension from 0 to 4, for a maximum of 20:

| Dimension | 0 | 1 | 2 | 3 | 4 |
| --- | --- | --- | --- | --- | --- |
| Causality | confuses time/order | recalls one rule | states all clauses | identifies concurrency | derives transitive consequences |
| Clock algorithm | cannot update | increments locally | handles send/receive | traces total order | explains implication boundary |
| Correctness | repeats mechanism | names safety | explains queue conditions | finds counterexamples | separates safety/liveness/fairness |
| Evidence and assumptions | treats as benchmark | names one assumption | recognizes proof-based evidence | maps failure assumptions | critiques external/physical order |
| Applied design | incomplete | generic timestamps | workable layered plan | justified clock choices | robust offline/failure/out-of-band design |

Interpretation: `0-5` revisit partial orders; `6-10` partial understanding; `11-15` operational understanding with gaps; `16-18` strong; `19-20` research-ready reasoning.

> Answer all five questions and the applied exercise before asking for explanations. Label important statements as **paper-supported**, **your inference**, or **deployment assumption**. I will score the rubric, correct misconceptions, explain weak points, and update the vault afterward. The answer key remains intentionally unrevealed.

