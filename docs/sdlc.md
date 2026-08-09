# GRAD+E — The Method (`sdlc`)

**Version:** 0.6.16 · the innermost layer — the lifecycle itself
**Part of:** the GRAD+E document set (see `overview.md`). This is the **method**, true regardless of tooling. The test it must pass: **you could follow it with a notebook and git.** Anything naming a language, a state machine, or a gate substrate belongs in `tooling.md`.

First runnable version. The pipeline, the phases, the verdict outcomes, and the git model are settled enough to run a real spiral. A few things remain deliberately open (§12) — but they're flagged as *run-discovered*, not unfinished: they're the questions practice answers, not argument.

---

## 0. What this is

GRAD+E is a small development lifecycle blending three older ideas, each for one gift:

- **Spiral** — *do the risky, unknown part first.*
- **Spec-driven** — *work begins from written intent.* Not a folder of requirement/design/task documents (popular tooling generates those; you don't need them). A **short written statement of what you want**, small enough to hold in your head, that the work builds from.
- **TDD red/green** — *test to find out whether you got it* (see §5: testing builds knowledge; a test proves a claim).

Built for a solo developer with many projects and long dormancy, so it carries one lightweight extra concern — **continuity**: enough written down that a project abandoned for six months is restartable. Continuity is a *byproduct*, not the point. The point is getting things done.

Not a benchmark-chaser — SWE-bench and kin are a **cautionary compass** (§11).

---

## 1. The human funnel — turning mess into something loopable

Before any loop runs, a human turns scattered input — notes, bugs, half-ideas, gathered observations — into something a loop can *start from*: a **spec** (for build work) or a **spike anchor** (for exploration). This is **Gather feeding Groom**, and it does two jobs:

1. **Shape** the mess into written intent small enough to loop on.
2. **Decide what's worth a spiral** — and what's a note, or too small to bother with. *This triage is Groom's job, not the agent's.* The agent later just takes the next groomed item; it never decides "is this a spiral" for itself.

This is the deliberately-human front of the method, and it is **deliberately thin.** It's the easiest part to ruin by over-tooling — the moment it's a form to fill out, it's the chore everyone avoids and the method starves at the top. Judgment, not procedure. Everything downstream is only as good as what the funnel produces; the tooling should *not* try to automate it.

**What Groom produces is an *anchor* — and the anchor is polymorphic.** A spiral can open from any of several anchor kinds, and Groom picks the lightest one that fits:
- a **groomed task** — the default; a short written intent. Most spirals.
- a **research spike** — an exploration anchor, when the work is "find out," not "build."
- a **work-item** — a *coarser* container for a substantial body of work that will take several spirals (milestone-ish). Optional.
- an **ADR** (a recorded decision worth recovering: context, decision, rejected alternatives) — optional.

**Work-items are a coarser, optional *anchor*; ADRs and MDRs are *artifacts*, not anchors.** A **work-item** is roughly a milestone's worth of intent that many spirals execute against — a coarse anchor, made *only when warranted*, at **Groom's judgment** (separation of concerns: the agent never decides to mint one). An **ADR** (Architecture Decision Record) is **not** a thing you open a spiral *from*; it is an **artifact a spiral *emits*** at Determine — written when a decision *constrains future spirals* and would otherwise get relitigated. An **MDR** (Machine Decision Record) is the same artifact shape for a decision the *agent* made within **delegated execution scope** — recorded for audit and override, and explicitly **not** constraining architecture. The provenance split is load-bearing: **ADR = a human *architecture* decision** (the agent structurally *cannot* author one, the same way it cannot Groom); **MDR = a machine *execution* decision**. None of these is per-spiral paperwork; a typical spiral produces none. This is also what finally gives the **milestone** layer its substance — it's the home for work-items and for the decision records (ADRs/MDRs) its spirals leave behind. Nobody is required to use any of them; use what the work actually needs.

**Groom is N:M, and it authors the dependency graph.** Groom is not a 1:1 transform of one note into one anchor. It takes **one or more findings and produces one or more anchors**, choosing among a wide verb-set: **split** a finding into several anchors, **shape** one into a single anchor, **merge** several into one, **accumulate** small ones until together they're worth a spiral, **compute the dependencies and blockers** among them, or **originate** an anchor outright — Groom is not purely derivative; it may mint work the findings only implied. The dependency work is load-bearing downstream: **the `blocked-by` edges Groom draws *are* the pool's dependency graph** that the runner's selection query reads (`runner.md` §4 — the query ranks *over* this graph; the human authors the ranking *policy*, but the graph itself is Groom's product). A pool the runner can walk exists only because Groom drew its edges.

**The anchors are the human's to form; sizing is optional.** Groom owns the **anchor** — *what the unit of work is*, and *that it is ready and acceptable to run.* It does **not** owe a size. A t-shirt estimate is an optional output, never a required step: frequently size doesn't matter — a small anchor is a fine warm-up, and more often big-or-small is simply irrelevant once the anchor is groomed and acceptable. What Groom must not skip is the **readiness/acceptability judgment**; the estimate is take-it-or-leave-it. So "the anchors are the human's" means the human owns *the unit and its readiness* — not that every anchor carries a number.

---

## 2. The shape: a four-phase loop, with Evaluate at the seam

The name spells it: **G**ather → **R**esearch → **A**ct → **D**etermine, **+E**valuate.

**+E (Evaluate) sits at the seam between cycles, and it's entirely human.** Logically it's *last* — the judgment that closes a line of work ("did that matter; is it still worth continuing?"). Operationally you perform it *before re-entering* ("does this still matter before I start again?"). Same act, two faces — the evening star and the morning star. You insert it whenever it's worth asking (returning to a project, a stale backlog, a goal that moved). No procedure, no tooling.

**G-R-A-D is the loop.** The trick that keeps it light: **each phase is a question every spiral asks, and any phase may answer "nothing here."** Phases are always available; the kind of work decides which carry weight (§4). Ceremony scales because phases *collapse*, not because you turn a dial.

---

## 3. The four phases

**Gather — what prompted this?**
Every spiral opens from an **anchor** — one of the kinds Groom produces (§1): a groomed task, a research spike, or a work-item (a bug, incident, or hunch is shaped into one of these first; ADRs/MDRs are *artifacts a spiral emits*, not things you open from — §1). Hard rule: *you cannot open a spiral from nothing* — the failure this prevents (resuming from a stale summary and inventing work) was real and expensive. Gather is also the always-on buffer between spirals.

**Research — what do we need to know, decide, or build toward?**
The most variable phase. It can be a **simple preamble** to Act, a **complex preamble**, **the whole spiral** (a spike — exploration is the point, Act ≈ nothing), or a **dead end** that concludes "this needs a different loop" (Determine then proposes that next loop — Research doesn't start it).

**Research may be delegated to a subagent, and it is the one phase that should be.** It is the context-heaviest phase — a run may read most of the spec to size one anchor — and its output is *findings*, which is precisely the shape that survives a context boundary intact. A subagent reads wide, spikes the riskiest unknown, sizes the work, and returns **one bounded report**; the parent's context stays small without losing what the reading produced.

**This is not the fan-out that is forbidden elsewhere.** Parallelism in this method is **cross-project, one spiral each** — never many subagents inside one project, because concurrent proposals against a single human's Ready capacity destroy the coherence the human-Ready invariant exists to protect. Research-as-subagent is not that: **it produces no proposals.** It reads, spikes, sizes, reports — nothing arrives at the Ready boundary and nothing competes for verdict attention. The constraint governs parallelism *at* that boundary; this is delegation *inside* one already-open spiral's phase. One anchor, one spiral, one report; spiral count and concurrency are unchanged.

**The report's shape is fixed, and that is what makes the delegation safe.** Free prose re-imports the context problem the delegation was meant to solve, and lets the delegate smuggle judgment into a summary. Fix it: **the riskiest unknown, what was read, what the spec said about it, a proposed breakdown, and any deferrals named.** The subagent **holds no authority** — it cannot open, propose, or fire anything; the parent proposes and the human decides. That is the general form of every delegation here: **the party that reads is not the party that decides**, and a fixed report shape is how that stays true.

A key move lives here: **Research may build a throwaway prototype to de-risk before committing.** If you're refactoring into unfamiliar territory — say, going zero-alloc with `Span`/slicing when you haven't done it — you *play* in Research: prototype, measure, find out if it's even feasible, and only *then*, at the end of Research, commit to the structure and write the tests that lock it in. The prototype is reference, not foundation; the knowledge and the resulting tests are what carry forward.

Research begins by recording the **p2p baseline** (§5) — the project's last-known-good state, the point later results are compared against. (In the git model this is just the spiral branch's fork point — no separate snapshot needed; see `tooling.md`.) For build work, Research ends with the new **f2p** written and validated red. **Do the riskiest, least-known part first.**

**Act — make it match the spec, then clean it, then verify.**
Three movements: **green** (make the system satisfy the spec / the f2p), then **refactor** (**required, not optional** — improve the shape of *both the production code and the tests* while keeping everything green), then **verify** (the full p2p suite still green, nothing regressed). For refactor/migration spirals the bulk is here; for a spike, often nothing.

**Why refactor is a required movement.** "Green-fastest, never clean" makes every spiral a rushed-to-green increment, and over a milestone the codebase — *especially the test suite* — ossifies around whatever went green fastest (the strangler-fig-in-code; observed sprawling one undifferentiated test project across a whole clean-room arc). The method guarded *deferral* debt but had no mechanism for *implementation* debt. So **act-exit is not satisfied by green alone — it is satisfied by green → refactor-pass → still-green.** The refactor movement explicitly covers the **test suite**: factor shared fixtures, organize tests *by the unit under test* (not chronologically by spiral), remove duplicated setup, keep the suite a maintained artifact rather than an append log (see `engineering-constitution.md`, test architecture). "Green means green *and clean*," never "green fastest." The escape hatch for a *human*-spotted quality problem that slips through is the **quality send-back** (§3, Determine): behavior right, tests frozen, refactor only.

Act can **hit a wall** — the approach fails, it's harder than the spec assumed. When it does, the spiral isn't rescued in place: it closes (abandoned), its findings survive, and a *later* loop researches why. Because each spiral is its own branch, "closes" just means *the branch never merges* — there's nothing to undo (see Determine, and `tooling.md`).

**Determine — what do we now know, and what's next?**
A human reads the knowledge the spiral built and renders a verdict — **accept**, **park**, **abandon**, or **send back** — and may also note a question for a future loop (including "this needs more research" — a legitimate, advancing outcome). It points both ways: it *closes or redirects* this work and informs what the human *opens* next.

The verdict is one of **four**. Three are **terminal** (the spiral ends); one — **send back** — is **non-terminal** (the spiral returns to Act). They're distinguished by **what happens to the work** (each spiral runs on its own branch off `development`, so the terminal three are just "merge or don't" — see `tooling.md`):
- **Accept** — *seal it.* The f2p joins the permanent suite; the spiral branch merges to `development`.
- **Park** — *set it down.* Not done, not wrong — just not-now (blocked, or wants a different direction). The branch is left unmerged but *kept*, with a handoff doc (`agent-guide.md` §8) recording resume notes. Resumable.
- **Abandon** — *walk away.* Wrong direction or hit a wall; the branch simply never merges. `development` was never touched, so there's nothing to undo. The WIP dies on the branch; **the findings survive** (they live off-git, so no git operation can lose them).
- **Send back** — *not yet.* The work is neither wrong nor done — it needs more Act. Determine returns the spiral to its **Act** phase **on the same branch** (the Act-exit machine gate re-applies on the way back), rather than merging, parking, or abandoning. The **only non-terminal verdict**: it neither ends the spiral nor touches `development` — it re-opens the work for another pass. (This is a `D→A` hand-back within one spiral; distinct from a Gather-level "this needs a *different* loop," which abandons and opens a *new* spiral.)

Abandon and Park are nearly the same git act — both leave the branch unmerged — and differ only in *intent* (recorded off-git): Park means "I'll come back to this branch," Abandon means "I won't." There is no reset and no snapshot to roll back to; the branch *is* the isolation.

A second, informal stop exists everywhere: if something *feels* wrong, halt to Determine, no justification required. Felt drift is a legitimate stop signal (it preceded a past failure twice, ignored). Stopping is cheap — see `agent-guide.md` on the handoff doc — so pull the cord freely.

**Capability-reconsideration.** When a spiral ships a new *operating* capability — a tool the build itself could now run under — Determine asks one question beyond the verdict: *did what we just built change how we should be working, and should the build now adopt it?* This re-examines the **frame**, not the backlog (distinct from "what's the next spiral?"), and it is caught **here, at the verdict**, precisely so the answer can feed what the human opens next — or send the current work back — while those paths are still open. It is a **notice, not a decision**: Determine surfaces it, the human decides (Evaluate), and **a restart enacts it.** Uptake is not a spiral and not an anchor — adopting a built capability means a **fresh session**, which boots with the new commands loaded, the tool on PATH, and state cold-read from disk. That is the whole of the enactment, and it is cheap. The agent **cannot restart itself**; it asks the operator (`agent-guide.md` §9), and in a runner-driven run the runner's respawn at the boundary *is* the restart. **A capability built into a session that never restarts cannot be adopted by that session** — it will keep operating the old way because it cannot see what it just made. The failure it prevents: a build that constructs its own operating tool and never stands on it.

**There are two moments worth adopting at.** *On-ready* — as soon as the capability can do the work, before it is feature-complete; using it early is how its gaps get found, and it stops the build operating the old way one spiral longer than necessary. *On-stable* — again at feature-completeness, so the build runs under the whole thing rather than its usable core. Both are restarts; the milestone boundary is the natural home for the second.

**The metrics-surface — decision inputs, not gates.** Beyond the pass/fail machine gate, Determine *surfaces* the spiral's measurable footprint — coverage-delta and test-adequacy (does the f2p carry property/edge/load coverage, or is it a bare just-enough-to-flip test) — as **notices, not gates.** Act-exit stays the binary machine gate (green is non-negotiable and never a threshold on a metric); the metrics are *shown at the verdict* so the judgment is rendered *with* them rather than blind. Making a metric a hard gate would turn judgment into a gameable threshold; making it *visible at the decision point* is the point. These are also the discriminator for batch-verdict, below.

**Batch-verdict — reserve human judgment for where it's load-bearing.** A rubber-stamp verdict — the human looks, it's obviously fine, stamp — means the *machine* did the discriminating work and the human added nothing; ceremony by definition. So under an autonomous grant, a spiral that is **machine-provably-clean** (f2p flipped, all p2p green, refactor movement done, metrics-surface clean — no coverage drop, no bare f2p) has its Accept **proposed by the agent through the gate verb and held by the tool as a deferred confirmation**, and the spiral proceeds. The gate was fired, the tool holds it, the human's answer is *owed* — the verdict is **deferred, not waived**, and it is **not the agent's to render**. The human **confirms the batch at the milestone walkthrough** (§7) — the load-bearing verdict, rendered once against the assembled artifact, rather than N per-spiral stamps. **An unconfirmed batch blocks the milestone close**; the deferral has a collection point, and the close is it. A spiral is **kicked out of the batch to interrupt the human** when judgment is genuinely required: a send-back candidate, a metrics-surface anomaly (coverage drop, bare f2p, an unexpected regression touched), a felt-drift stop, or capability-reconsideration. So the human's verdict concentrates where it matters — the *plan* (the ratified breakdown, `roadmap.md`/Groom) and the *milestone* (the walkthrough) — and the machine handles the clean middle. (The allowlist and the gate policy, `§8`, are the human's lever on how much interrupts; the spine's actor-check on `close-milestone` and the machine gates are config-independent regardless.)

**Send-back has a reason-mode: correctness vs quality.** Send-back returns the spiral to Act, and it carries *why*, because the two reasons scope the agent differently:
- **Correctness send-back** — the behavior is wrong; the tests may change.
- **Quality send-back** — the behavior is *right* and the tests are **green and FROZEN**; the agent may not weaken or rewrite a test to make a cleaner implementation pass — it must refactor *under* the green set. This is the human's escape hatch for green-but-ugly that slips past the required Act-refactor movement.
The reason is a first-class mode on the verdict, not a free-text note the agent might misread — because a quality send-back misread as correctness lets the agent rewrite the tests, defeating the point.

**A close names nothing that follows it.** A verdict seals *this* spiral and stops there; `close-milestone` takes no argument and opens nothing (`tooling.md` §2). Neither act queues, proposes, or names the next unit of work — and an agent reporting a verdict does not append "next up is X." What comes next is a **separate decision, made later, by the human**: forming and Readying the next anchor is Groom's (§1), and opening it is a gate of its own. Naming it at the close quietly converts a verdict into a commitment and lets the agent do anchor-forming by suggestion — the softest version of the thing the open gate exists to prevent. The gap after a close is a real, wanted state, not an omission to be helpfully filled: it is where the walkthrough happens, where a spec patch can land, and where the restart-to-adopt fires.

---

## 4. Spiral types — the same loop, different weights

A spiral is **not one shape.** A *type* is a declared **phase-profile**: which of G-R-A-D engage, which collapse, what "done" means. The set is **open** — a new shape declares its profile and joins.

| Type | Gather | Research | Act | Determine | "Done" means |
|---|---|---|---|---|---|
| **Task** (build, the default) | spec in | how + write the tests | green → refactor → verify | accept | spec met; tests prove it |
| **Spike** (research) | a question | **the whole spiral** | ≈ nothing | what did we learn? | a finding or a sharper question |
| **Refactor / Cleanup** | a smell | *usually light — but can be a full prototype* (e.g. de-risking a zero-alloc rewrite) before committing tests | **the bulk** | still green? | same behavior, better shape |
| **Migration / Update** | one intent | "same behavior, new substrate" | **many mechanical changes** | still green? | moved, nothing broke |
| **Bug swarm** (batch) | collect the bugs | ≈ nothing each | many small fixes | accept the batch | the batch is cleared |

A spike is "the loop with Act≈0"; a refactor is "Research-light *unless* it needs a prototype." You stop paying task-shaped ceremony on spike- or swarm-shaped work.

*Draft call:* the type is a starting profile, not a cage. A "task" that needs real exploration grows a Research phase; a refactor into the unknown grows a prototype. The profile guides ceremony; it doesn't bind the work. **And because it doesn't bind the work, type is *descriptive human vocabulary*, not a field the tool enforces or even requires** — the spine does not branch on it, an unknown type is never an error (the set is open), and a spiral may carry no declared type at all. Type is how a human *talks about* a spiral's expected shape while grooming; it is not a gate, a validation, or a recorded mechanism field. (A run that built type into the spine as a stored field found it carried no weight — nothing read it — and is unwinding it; the spec's position is the one stated here.)

**What *is* load-bearing is the f2p, not the type.** The profiles above differ in their ceremony, but the spine doesn't read a type label to decide how to gate them — it keys on **whether a code-shaped, machine-checkable f2p was registered.** That single fact, not the human's chosen word, is what determines whether the machine act-exit gate has anything to assert:

| Profile | f2p shape | Machine act-exit gate |
|---|---|---|
| **Task** | a new failing test, validated red | **applies** — red→green is the proof |
| **Spike / decision** | none (honest-scope) | **does not apply** — there is no failing test to assert against; the human Determine gate is the whole proof (§8) |
| **Refactor / Cleanup** | the *existing* suite stays green (no new red) | **applies as a regression guard** — the proof is "nothing went red," not a new pass |
| **Migration / Update** | mixed: new tests for new behavior + suite-stays-green | **applies to both parts** |
| **Bug swarm** | one failing test per bug, batched | **applies per fix**; one verdict for the batch |

So the mechanism is honest about itself: a Spike isn't "a type the spine treats leniently" — it's a spiral that *registered no f2p*, so the machine gate simply has nothing to check and the proof falls to the human at Determine (exactly the §8 honest-scope limit). This is why the profiles can differ in ceremony **without** type being load-bearing: the difference rides on f2p-presence, which is a real recorded fact, while the type word stays vocabulary. The phase-weights table is the human's *guide*; the f2p column is the spine's *actual key*.

---

## 5. Testing builds knowledge; a test proves a claim

This replaces the old "contract" framing entirely — there is no object between intent and code (that concept was a wrong import, removed).

**Testing is the activity that builds knowledge about the system. A test is the artifact that proves a specific claim.** The claim you most often want proven is *the system matches the spec* — but **performance, stress, security, and resilience are knowledge too, and here they're first-class.** A test answers a question about the system; "does it pass" is just the most common question.

Two objects, nothing between them:
- **Spec** — what you want (written intent, from the funnel).
- **Tests** — what proves you have it (and that it holds under load, attack, time).

**The f2p / p2p lifecycle** (fail-to-pass → pass-to-pass):

- **Start of Research — p2p baseline.** Run the existing pass-to-pass suite to confirm green, and note the point later results are compared against. In the git model this *is* the spiral branch's fork point — no separate snapshot ref. (Abandon doesn't reset to it; the branch isolates the work, so abandon just never merges — §6 of `tooling.md`.)
- **End of Research — f2p validated.** The new test(s) for this spiral are written and confirmed **red for the intended reason** (compiles, runs, fails meaningfully). A test that can't fail proves nothing.
- **End of Act — green + no regression.** The f2p now passes, *and* the full p2p suite is still green.
- **Close — f2p becomes p2p, and this is ENFORCED, not aspirational.** The spiral's new test stops being "this spiral's f2p" and **is promoted into the permanent regression set.** The correction: earlier versions *named* the f2p→p2p lifecycle but nothing enforced it — a clean-room arc dumped every test into one undifferentiated project, so "f2p" and "p2p" existed only as the transient property of *which test is currently red*, dissolving into an aggregate green count the moment it passed. That is not the discipline; it is the discipline's name without its substance. So the method requires **f2p and p2p be distinct, tracked sets**: the spine already keys the act-exit gate on f2p-presence — it now also **tracks the promoted p2p set**, and a spiral's validity is *f2p flips red→green AND every prior p2p stays green*, reported as two facts, not one aggregate. Promotion is part of the required refactor movement (above): the test is **refactored in properly** — moved to the right place, named for what it tests (not which spiral made it), de-duplicated, organized by unit-under-test — not left as a loose spiral-stamped file in a growing blob.

Why the two sets must stay distinct: a p2p regression ("you broke something") is a *different kind of alarm* than an f2p not going green ("you didn't build the thing"). Collapsed into one green count, that signal is lost — a spiral could weaken a prior guard and stay aggregate-green, unseen. The discriminating signal *is* the separation.

Other method asks of tests: **don't over-specify** (a test that pins down more than the spec rejects correct solutions — §11); **passing is knowledge, not a verdict** (green proves the literal claim; the *human* decides it means the spec is met — green ≠ correct); you may *flag* a wrong or frozen test but never silently edit a regression guard to pass (that forges the baseline). And: **the f2p is not a bar the author lowers to clear** — because the agent authors both the test and the code that passes it (unlike SWE-bench, where tests are given), "pass the f2p" is a weaker discipline here; the test-adequacy notice at Determine (§3, metrics-surface) surfaces whether the f2p carries real discriminating teeth (property/edge/load coverage), so a bare just-enough-to-flip f2p is *visible* at the verdict rather than silently sufficient.

**Structural properties are proven by construction.** A claim whose substance is *absence* — no gate-fire route under a surface, no rebase value in an enum — has no red→green to run; it is proven by topology and re-checked at the milestone walkthrough, never manufactured as a fake red.

---

## 6. The size of a spiral (open — held provisionally)

"One decision per spiral" and "one test's worth of evidence" both failed — trivial, over-ceremonied spirals. The working rule: **a spiral is one coherent piece of work worth opening and closing as a unit** — sized by developer feel, bounded at each end:

- **Big enough** that opening/doing/accepting pays for itself. A one-line rename is a commit through Groom, not a spiral.
- **Small enough** to be *one coherent thing.* Avoid the grab-bag — unrelated work under one "done."

The test of coherent: *could you state what this spiral is about in one breath?* If you need "and also," it's probably two.

> The **most-open question** (§12). Three attempts to settle it by argument failed; it's answered by *running spirals and watching where the size feels wrong.* Hold "one coherent thing" provisionally. Above all: **a spiral should advance the work — produce or decide something — not merely gather data.**

**A feature matures across spirals — the diagonal.** A feature is rarely built in one spiral. Its life runs a diagonal through the spiral sequence: **pre-work** first (build what the implementation will stand on — "do the risky part first" pointed at the feature's *dependencies*, before the feature itself), then an **implementation spiral that seeds an MVP** (a walking skeleton *of the feature* — deliberately minimal, knowingly incomplete), then **accretion** — later spirals, each doing their *own* coherent work, invest another layer in the feature as a byproduct-with-intent — until it is genuinely **feature-complete.** So a single spiral typically advances *several* features a notch rather than finishing one; and a feature is finished not by a dedicated "finish it" spiral but by the accumulated investment of many. (This is distinct from a vertical tracer — one thin slice through every layer at once; the diagonal is one feature deepening *across* slices over time.) In the construction arc the store enters as a "floor, kept minimal" and is later hardened *to what the selection query reads* — a spiral about selection deepening the store in passing; the portal grows from a static seed page to a full board to a gate queue across three milestones.

**The diagonal is pausable at sub-spirals.** Because the not-done states are first-class (Park, Send-back, Spike, and the runner's Block/resume — §3, §4, `runner.md`), a feature can stop *partway up its own maturation* in a held, resumable state and be resumed by a later spiral or a different clone — its partial progress carried in durable state (the pushed branch, `state.json`, the persisted knowledge store, §9). This is why a feature's climb can span more spirals and more clone-lives than any single spiral contains: the same persistence that lets a parked branch or a captured finding survive a container is what lets a half-matured feature be handed forward.

---

## 7. Spiral identity — numbering and milestones

A spiral's identity is **fixed at birth and immutable** — it never rebases when later counters move. This is what lets a branch, a handoff doc, and a findings file all share one stable name while the work is live or parked.

Deliberately **not** borrowing `MAJOR.minor` — that's *released-product* semantic versioning, a concern far above a spiral or milestone; reusing its words imports its baggage. Instead, three plain counters and one grouping:

- **Milestone** — the named layer *above* the spiral: a grouping of spirals toward a goal ("Reporting," "v1," "M3"). A milestone is a **delivery concept** — a themed, human-meaningful increment, tied to delivery rather than to any commit — and an item of work may span **one or many** milestones (groundwork laid in one, expanded in the next, matured later, as each milestone's theme calls for it). In ordinary use milestones form around delivery themes as work proceeds; a fully pre-computed milestone arc (as in a bootstrap) is the exception. A milestone is defined by a **goal + observable exit criteria** — it closes when its criteria are demonstrably true, not when it "feels done." **Exit criteria are written as observable, human-facing properties — never as mechanisms:** *"a human can open the portfolio and see the board," "a human can click to fire the verdict"* — not *"the route exists,"* not *"a test passes."* A criterion stated as a mechanism can be satisfied by plumbing with no usable surface — a JSON endpoint answering where a human needed a page — and a criterion a test alone can prove is a mechanism-criterion, since a test happily proves a route returns 200. **Green is knowledge, not a criterion.** An honest "not yet mechanically true — deferred to X" qualifier on a criterion is allowed and is better than quietly rewriting it. Everything milestone-scoped resets when the milestone changes; the milestone is also the home for the optional coarse anchor (work-items) and for the decision records (ADRs/MDRs) its spirals emit — §1.
- **Global spiral index** — increments on **every spiral birth**, and **never resets, ever.** The permanent unique handle and the timeline of everything that ever happened. (Branch names, handoff names, total-order sort all key off this.)
- **Milestone spiral count** — increments on **every spiral birth** *within the current milestone*; **resets** when the milestone changes. "Which spiral of this milestone." It counts *births, not survivals*: **Abandon and Park do not decrement it** — an abandoned or parked spiral still counts as having been opened in this milestone. The count measures attempts; *completions* are the separate completion count below.
- **Milestone completion count** — increments on a **successfully completed task** within the milestone; **resets** when the milestone changes. The accomplishment ledger for the milestone. (This is the counter that used to be miscalled "MAJOR"; it is *subordinate to the milestone*, hence it resets with it.)

Consequences worth stating:
- **Only the global index never resets.** A milestone change resets the two milestone-scoped counts; it does **not** touch the global index, and it does not un-count completed work.
- **Two in-flight spirals can share a milestone and the same completion count** (neither has completed yet) — that's *fine and correct*: the milestone hasn't advanced because nothing has completed. They still differ by global index (and by milestone-spiral count), so they never collide.
- **Identity is birth-stamped.** A spiral born in milestone A keeps its A stamp even if resumed after milestone B has begun (with a known wrinkle — §12).

*The milestone transition — specified from evidence.* The machinery was deferred until a milestone actually closed; one now has, so the proven shape is recorded (and only the proven shape). **Closing a milestone is a single human-authorized transition** — not a hand-edit of state. It: sets the new milestone name, **resets the two milestone-scoped counts to zero**, and **leaves the global index untouched**. It **always requires authorization, unconditionally** — and it is deliberately **not a gate seam**: no policy mode (`always-ask`/etc.) applies to it, because inventing gate-policy semantics for milestone-close ahead of a need would be mechanism-ahead-of-evidence. It **refuses while a spiral is active** (close the open spiral first). Writing a **retrospective** at close is an *optional* human continuity note (§9), **not** a step the transition mechanizes — baking narrative generation into the enforcement layer would reintroduce the parked "knowledge layer."
*Still thin:* the "refuse while a spiral is active" path was unit-tested and has since been **fired live** (proof-bearer: a full clean-room arc — three human-fired closes through the command surface, the agent-actor refusal proven en route). And the cross-milestone-resume stamping wrinkle (§12) remains open.

**Closing a milestone requires a walkthrough — a distinct verification act.** Before the close transition, re-check **every** exit criterion against the **built artifact, all at once** — not by trusting the per-spiral verdicts that accumulated along the way. This catches **cross-cutting gaps invisible at spiral scale**: routes that each passed their own spiral's tests but together add up to a milestone with no clickable surface will pass every spiral and fail only here. The walkthrough is where a milestone can *catch its own attempt to close early*. Four disciplines ride it: **literal-command proof** — a criterion naming a command is proven by *that literal command*, never an equivalent (an equivalent is mechanism-substitution one level down); **crit-derivation completeness** — every surface-bearing deliverable must derive a criterion in the human-facing shape, or it silently receives an API-shaped proof; **live-proof for machine gates** — fire the gate against a synthetic-but-real project through the installed tool, never a unit test plus reasoning, because the unit layer can pass while the integrated gate is miswired *(the milestone that builds a gate often cannot dogfood it — the first live fire is necessarily the next milestone, a boundary to flag rather than a hidden gap)*; and **the boundary is a window** — between the boundary report and the human-fired close, the milestone is open to receive human-minted work. Never reopen a closed milestone; mint the fix in the current era with the ruling recorded.

*The bootstrap exception.* Because milestone-close is itself a spine transition, it can't be mechanized for the milestones that *build* the spine — those boundaries are human-labeled until the spine exists, which then initializes its milestone state to reflect that prior closure rather than starting from zero. This is a one-time bootstrap seam, not a standing rule; see `tooling.md` §7.

---

## 8. Gates and gate policy

A **gate** sits at a phase seam and decides whether the spiral may proceed. There are two *kinds* of gate, and they are different in nature, not just severity:

- **Machine gate** — auto-evaluated, instant, **inviolable.** It never pauses for a human and a human cannot wave it through. (Act-exit: tests green + no regression. Research-exit: the f2p compiles, runs, and fails *meaningfully*.) A machine gate is a fact, not a judgment.
- **Human gate** — a judgment the human makes: accept, expand, or reject. It can pause. (Opening a spiral; the Determine verdict; optionally the Research-exit review.)

The four seams and their default gates:

| Seam | Machine gate | Human gate |
|---|---|---|
| **open** (Groom → loop) | — | authorize the spiral |
| **Research-exit** | f2p compiles + fails meaningfully | (optional) approve the approach |
| **Act-exit** | green + no regression *(inviolable)* | — |
| **Determine** | — | the verdict |

Earlier versions fixed exactly two human guards (open, verdict) and let "everything between flow." That was the right *default* but it hid two things that were always there: the machine checks at Research-exit and Act-exit. Naming them as **machine gates** makes explicit that they are *enforced even when no human is watching* — which is what makes unattended operation safe.

**Machine gates assume a code-shaped deliverable.** Both machine gates are defined over tests — Research-exit wants an f2p that fails meaningfully; Act-exit wants the suite green. A spiral whose deliverable is a *decision, finding, ADR, or document* (a spike, or a design/decision spiral) has no such test, so **there is no machine gate to evaluate**: research-exit/act-exit are asserted true on **honest-scope grounds** (the deliverable is the finding; the human reads it at Determine), not machine-verified. This is a real, recurring limit of the gate model — not a gap to be filled — confirmed across multiple decision-shaped spirals: some deliverables are irreducibly human-judged, and for them the **Determine human gate is the actual proof**, the machine gate simply not applying. (A second, subtler limit holds even for code spirals: the Research-exit gate proves an f2p *can* fail, never that it was written *before* the implementation — test-first **ordering** stays honor-system even with the gate.)

**Gating is a policy, set per run.** Each seam's *human* gate has a policy:
- **blocking** — the gate stops progress until satisfied (the default).
- **permissive** — advisory; it doesn't block, but the agent may escalate it.
- **deferred** — the agent **never fires the gate verb**. It advances the spiral *provisionally* into a **pending** state using its own verbs (`take`, `propose` — `tooling.md` §2), and the operator renders the real verdict later against the batch. The gate is *unrendered*, never waived: the spiral proceeds, the ruling is owed, and milestone-close refuses while any pending remains.

> **No policy removes a human gate.** There is no disposition under which a human gate ceases to exist, and no path by which the agent reaches the far side of one by *not calling* it. Every human gate is invoked through the tool on every run, under every preset; what a policy changes is **when the human's confirmation is collected** — now, or batched at the boundary — never **whether** it is. A gate a policy could delete is not a gate; it is a suggestion with a stern name. (This is the same reasoning as `tooling §2`: the load-bearing thing is the spine's actor-check, not the caller's good behaviour — and an actor-check cannot fire on a call that was never made.)

Named presets (run templates) over those per-seam policies:
- **always-ask** — every human gate blocking. Maximum control.
- **autonomous** (the "let it run" batch mode) — human gates **deferred**: the agent moves take→propose→take without stopping for a decision at each seam, **never calling a gate verb** — each `propose` stages a recommendation and clears the active spiral, so the next can be taken. The run flows; the pendings accumulate as a *chain* (the one-active-spiral rule serializes them, so the operator drains a narrative rather than a pile); the operator renders the **full** verdict on each — Accept, Park, Abandon, or Send-back, never a flattened yes/no — or bulk-accepts the chain. The inviolable machine gates still hold throughout — **it cannot ship red** — and the pendings **must be drained before the milestone can close.**
- **soft** — human gates at Research/Act permissive (flow, escalate when needed), open and verdict blocking.

Per-task **overrides** adjust the next gate(s): `tighten-once` / `tighten-sticky` (raise strictness), `loosen-once` (lower it — **human gates only; machine gates are inviolable**). All overrides are logged.

**The invariants — the safety core (these never bend):**
- **A human sets the policy and fires the human gates. The agent may *escalate* (ask for more human involvement) but never *de-escalate*** (downgrade a gate, relax the policy, or wave one through). Choosing `autonomous`, issuing `loosen-once` — exclusively human acts. In `autonomous` mode the human has authorized the *cadence* by selecting the template — not the verdicts, which are still owed.
- **Absence is not authorization.** The agent cannot select or change the policy, and **silence is not a selection.** A prompt that times out, an operator who has stepped away, a session started with no policy declared — none of these constitute a human act, and none may resolve to a looser posture than the one already in force. **Where the grantor is absent, the run holds at the gate**; it does not proceed on the theory that nobody objected. An unset policy resolves to the *tightest* available, never the most permissive: the failure mode that makes this necessary is a run defaulting itself to `autonomous` on a timeout and then exercising the authority it had just handed itself. Fail toward stopping, not toward proceeding.
- **A convenience flag in the harness is not a policy.** Whatever permission-skipping or auto-approval a *harness* offers governs that harness's own prompts; it says nothing about this method's gates and cannot set, loosen, or satisfy one. "I told my tooling to stop asking before it runs commands" is not "I authorized the verdicts." The two live in different trust domains and must not be inferred from one another (`tooling §2`, the presence rule).
- **Machine gates are inviolable — even to a human.** *A human may never declare red is green*; that would fork reality into two parallel truths. A failing test is not a thing anyone overrides; it's a thing you fix or abandon.
- **Intent-ambiguity is not a gate override.** If the blocker is "the intent itself is unclear," that escalates to **Evaluate** as an intent change — it is not loosened past.
- **Autonomous governs *cadence*, never anchors — and never the verdict itself.** Selecting `autonomous` **defers** the human gates: the agent proceeds through phase seams and opens the next **already-groomed** anchor without waiting for a human fire at each one, while every gate is still called through the tool and every confirmation still owed. It does **not** transfer **Groom** authority. Gate and anchor-forming are orthogonal: a gate answers *"may this proceed through an authorization point?"*; anchor-forming answers *"what is the unit of work?"* — and the anchors are the human's to form (§1), under **every** preset. So under `autonomous` the agent still runs **one groomed anchor at a time**, drawn from the human's anchors; it never gets to **form anchors** (decide what the units are), **chain non-orthogonal anchors** of its own devising, or otherwise do Groom. "Run unattended" means *don't pause at the gates* — not *decide the work*, and not *answer for the human later*. (Treating a whole milestone as the autonomous unit-of-run quietly hands the agent that milestone's anchor-forming — what its spirals are, and in what order — which is Groom's, not the preset's to give.)

**Always-on, regardless of phase or policy** (the andon cord): **Gather capture** is always available (you can always record an observation), and **Evaluate escalation** is always available (you can always pull the cord and stop). No policy can switch these off.

**Blocking, and the movable review point.** A spiral can reach a point where it *cannot proceed* — not a verdict (the spiral isn't done), but a halt awaiting something: a human review, a `blocked-by` dependency that hasn't landed, an external input, or the human needing to go learn something before they can rule. The spiral signals this with **`grade blocked`** — **one state**, carrying an **optional free-text message** (for the human; the machine treats all blocks alike, with no reason-code taxonomy yet). It is the runtime counterpart of the pool's static `blocked-by` edges.

Human-review points are **movable.** A human-review gate *is* a block, and a human may **inject one at any phase seam, mid-spiral, by override** — e.g. start a spiral wanting review at Research-exit, then, on seeing the research, *also* want review after Act before the agent's half of Determine. The review topology is set by the unfolding work, not fixed at Groom (the runtime face of "discovery weight varies" — add eyes where *this* spiral turns out to need them).

What happens to a blocked spiral — its container pausing and later rehydrating — is the **outer runner's** concern (`runner.md` §3), and is **invisible to the spiral**: the spiral signals `blocked` and stops; it does not know it is paused, squashed, or resumed. The inner method knows only that *a spiral may halt awaiting input and may later resume* (§9).

---

## 9. Continuity — the thin layer

What makes a dormant project restartable, kept as light as it works:

- **Intent** — the one-line "why."
- **The tests** — they preserve *behavior*, most of what you forget.
- **A short note, only when a decision is worth recovering** — judgment-gated and rare. No record-per-choice, no corpus. *Notes faster than code = overdone.*

The test of enough: *after months away, can you read the intent + tests + the few notes and know why the project is the way it is?* The richer "knowledge layer" of earlier versions is parked — available if practice shows you miss it.

**Resuming a parked spiral — the staleness check.** A parked spiral records a thin **footprint**: which specs, files, and decisions (ADRs) its findings leaned on. On return, you don't blindly trust old findings — you check whether the footprint *moved*:
- **Barely moved** → the findings are likely still good; a cheap diff confirms it and you resume.
- **Moved a lot** (a depended-on decision was superseded, a touched file changed substantially) → the findings are *suspect*; re-research that part before continuing.

The check is the size of the footprint, not the whole project — so it's cheap, and it's exactly what dormancy needs: a fast, honest answer to "can I trust what past-me figured out?" (This restores a real v0.4 capability — the version-as-staleness-oracle — re-expressed against specs/files/ADRs instead of the dead contract-version scheme.)

**Resuming onto a moved base.** Beyond the footprint: a parked or blocked spiral's *base* (`development` at its fork point) may have **moved** while it waited — another spiral Accepted. On resume this is a git-computed routing: **base unchanged** → resume; **moved but the branch merges clean** (orthogonal work) → merge; **moved and the merge is dirty** → **abandon and re-groom fresh** against current `development`, carrying the captured findings forward. **Never rebase** — it rewrites the spiral's commit history and launders the f2p red-before-green trail (the provable-from-git property). Abandon-fresh is the safe default *because the findings already live off-git* — abandoning loses the stale branch, not the knowledge, and the fresh spiral is a low-discovery re-run informed by the banked pass. (The outer runner *triggers* the resume; this routing is the inner policy it applies — `runner.md` §6.)

---

## 10. How a spiral runs, end to end (the common case)

1. *(human, optional)* **Evaluate** — does this still matter?
2. *(human)* **the funnel** — Groom turns mess into a spec/spike and decides it's worth a spiral.
3. **Gather / open** — take the next groomed anchor; name the type by its phase-profile.
4. **Research** — note the p2p baseline (the branch fork point); for build work decide *how* and write the f2p (validated red); riskiest unknown first; prototype if needed.
5. **Act** — green → optional refactor → verify (p2p still green).
6. **Determine** — accept (merge), park (keep unmerged, resumable), or abandon (never merge); findings survive regardless.
7. *(if warranted)* one short note of a decision worth recovering.

A spike skips 5. A refactor's 4 may be a prototype. A swarm runs 3–6 once for many fixes.

**Commit granularity is the red→green trail's mechanism — four commits per spiral, not one.** A single lumped `Spiral N: …` commit means **nobody can ever check out a commit and see the f2p failing**: the trail exists in the run's report and *not in the artifact*, so red-for-the-right-reason is attested rather than auditable. Split it: **open** → **Research** (lands with the f2p *failing* — a real red commit) → **Act** (lands green) → **the verdict**. That is what makes the discipline checkable by someone who was not present. *(Do not retrofit this onto merged history: a reconstructed red commit is a **claim about** a red, not a red — manufacturing the evidence defeats the reason for wanting it. Going-forward only; note the gap where it applies.)*

---

## 11. What SWE-bench warns us about

Not a target — a warning about industry-wide failure:
- **Over-specific tests reject correct solutions** → test the intent, not the incidental shape (§5).
- **"Passes" ≠ "correct"** → the human renders the verdict (§3); green is knowledge, not acceptance.
- **One rigid task-shape doesn't survive varied work** → types are open (§4).

Read backwards, it tells you the rigidity to avoid. Much of this method's flexibility is a response to it.

---

## 12. Deliberately not settled

- **The size of a spiral (§6).** Most-open; provisional only. Two refinements now hold: the unit tracks **discovery weight, not scope**; and the gate ceremony sets a **floor** — a unit below the discovery weight that justifies the gate tax is a *step inside* a spiral, not a spiral (the lived failure was "death by a million permissions" on a single-decision spiral). **Established sub-property:** a from-spec bootstrap *structurally cannot* calibrate anchor-forming or produce sizing evidence — the spec absorbs the discovery, so no bootstrap spiral carries real Research weight (31 spirals across two runs, all the tool building itself). The keystone is reframed, not closed: only a **real domain project** (or a mid-band ring like a non-trivial different-stack spiral) can move it.
- **Stage exit criteria.** What *checkably* marks a phase done (e.g. must the f2p compile before Research exits — a hard rule, or keyed on whether the profile *has* an f2p at all, per §4?). The seam where the method becomes enforceable.
- **Consolidation rhythm.** When/how the f2p→p2p "refactor in properly" step and broader file consolidation happen (a step? a periodic spiral?), and — given the ephemeral-container infra — *consolidation must commit before teardown* or the work is lost (`tooling.md`). The git *model* is settled (branch-per-spiral, merge/keep/never-merge); the consolidation *rhythm* is not. Feel the accumulation first.
- **Numbering / milestone machinery (§7).** Concept settled; mechanism deferred. Open wrinkle: a spiral resumed across a milestone boundary carries an old milestone stamp.
- **The per-type subflow profiles — structure settled (§4); non-Task profiles await validation.** *Resolved from the earlier "make `type` load-bearing" framing, which contradicted §4 and was wrong.* The phase-weights table and the load-bearing dimension are now both in §4: the profiles differ in ceremony, but **the spine keys on f2p-presence, not on a type label** — type stays *descriptive vocabulary*, and the "gate-tax-per-type" idea was a phantom (there is no tunable tax; there is only "did this register a code-shaped f2p or not," which is binary and already recorded). ADRs/MDRs are *artifacts a spiral emits*, not types. What *remains* open is **evidence, not structure**: the non-Task profiles (Refactor, Migration, and NFR-deepening) have only ever been *felt* (the decision-spiral friction), never *run* — because no spiral in any run has ever deepened an already-accepted feature. The first real test is a milestone that does exactly that (`operationalization` / M4), which is the run that validates whether "the existing suite stays green" and the regression-guard gate behave as §4 asserts. Held for that run, not for more writing.
- **Multi-project / unattended operation.** Out of scope here (`projectServer.md`).

> **A caution the method applies to itself:** don't add mechanism ahead of evidence. Most of what's open is open because it should be *discovered by running the method*, not decided by writing more of it.

---

## Lineage (brief)

GRAD+E began as "Spiral + Spec + TDD," grew an elaborate epistemology over many drafts, and was cut back to a lifecycle — epistemology demoted to the thin continuity layer (§9), mechanism moved to `tooling.md`. The "contract" object (a wrong import) was removed and replaced by "testing builds knowledge" (§5). Two early implementation branches produced the guards (§8) and the agent's operating rules (`agent-guide.md`). Discipline throughout: *don't build mechanism ahead of evidence.*
