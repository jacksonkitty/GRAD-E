# flow.md — managing the flow the construction arc built

**Version:** 0.6.16 · **Status:** design-capture, read-when-reached (M4.5+). Out of construction scope — a construction agent (M0.5→M4) does not read this.

<!--
This is not a roadmap. The roadmaps plan WHAT gets built and WHEN (milestone by milestone);
this doc is one altitude up — HOW the built machine RUNS as a flow, and what has to be
wired for the flow to manage itself. It reads `../emerge/roadmap.md` and `roadmap-moonshot.md` first;
those govern the milestones. This governs the flow across them.

Provenance: distilled from a pioneer run that built the construction arc
and then FAILED at the flow level — it built the tools and never ran under them, captured
nothing, fired gates through the wrong path, and never restarted to adopt what it made.
The failure was not in the components; it was that the flow had no management layer.
This doc is that layer.
-->

## The vantage: M4.5 looks back

Through M0.5→M4 the vantage is *inside* construction — you are a spiral executing spirals, heads-down in the making, and you cannot see the flow *as a flow* from in there. **M4.5 is the first vantage with altitude to see the whole construction flow at once** — built, behind it, examinable. So M4.5's job is not (only) to stand up moonshot infra; it is to **examine how the flow the construction arc produced gets *managed*** — and to plant the fixes that make it manageable.

M4.5 is therefore **diagonal, not component-shaped.** It does not build a "flow-management component." It **reaches back** across the already-built arc and invests fixes into the collateral that runs it: a drive into M0.5's provisioner, criteria-delivery into every milestone's boot, active orchestration into the runner M4 sketched. *M4.5 work, earlier collateral.* That reach-back is the diagonal, and it is why M4.5 has no tidy home of its own — its work lands everywhere the flow runs.

## The load-bearing conclusion: persistence is not management

The naive fix for continuity is a **persisted mount** — a drive that survives container teardown, so knowledge does not die with the clone. That is necessary and **not sufficient.** A drive is passive; it *holds*, it does not *move*. Persistence gives you *survival of data*; it does not give you *management of flow*. **A drive is not enough.**

What is missing is the **active** layer: something that, at each lifecycle boundary the runner owns, *moves and reconciles* — not just lets data sit. That is the runner's job, because **only the runner sits at both ends of the clone lifecycle** (it spawns, it tears down). The agent cannot do it (it cannot even restart itself). The store cannot do it (it is passive). So:

**The runner must become an active flow-orchestrator, not a spiral-runner with a drive attached.**

Concretely, two runner-owned operations, wired to the boundaries the runner already controls:

- **Drain-and-reconcile on teardown.** When the runner tears down a session's container, part of teardown is *draining the session's learnings into the store* — the merge-back. This rides the existing **teardown gate** ("no teardown reports a loss as kept," `../emerge/runner.md` §1): the gate already refuses teardown until a terminal verdict fired; it now also ensures the session's knowledge is drained before the container dies. Same guard, wired to move knowledge, not just verify the verdict.
- **Load-and-orient on spawn.** When the runner spawns the next session, part of boot is *loading the store into the fresh context* and *delivering this milestone's real exit criteria* — so the fresh session starts oriented (state + criteria + inherited knowledge already in hand), not blank and not carrying the last session's stale context.

## The store is the kage-bunshin merge-channel — but only if both ends are wired

We have no true clone-merge (no shadow-clone dispel that returns experience to the origin). What we have is a **persistence-mediated substitute**: a session captures on the way out, the next cold-reads on the way in, and the store is the shared memory between them. That converts a **Meeseeks** (spawn, work, pop, *forget* — clean context, zero advancement) into something **kage-bunshin-enough** (spawn, work, *merge-back*, next-one-inherits).

But the store is **passive** — it is the *medium*, not the *channel*. A medium is not a channel; a channel *moves* things. The two moving operations are the wiring above:

- **capture-on-dispel** = the merge-back (drain-on-teardown)
- **inherit-on-spawn** = the merge-forward (load-on-spawn)

**What drains and loads is a *fraction*, not everything — the information-flow ladder.** Information escalates through homes, and only a fraction crosses each wall; most correctly dies at the rung it entered. The rungs, and who each serves:

- **context** — the clone's working reasoning. Most of it stays here and dies on pop; that is correct, not loss.
- **file, ambient and agent-owned** — two files, two jobs. `memory.md` is *same-session continuity* (`--resume` after an interrupt — the **same** clone resuming, not a hand-off; distinct from `park`, which is a deliberate terminal verdict). `gather.md` is the *intake pool* — rough-typed tasks and work-items, whose **primary** consumer is Groom (it shapes them into spirals); `grade knowledge` is a **secondary** consumer that *raids* the pool for its findings-fraction. *(`gather.md` is the pre-tool rung of this pool: an ambient agent file before the portal owns capture. Once projectServer's Gather box exists (M3), the same pool becomes the managed substrate `local/store/gather.jsonl` — same pool, same consumers (Groom primary, knowledge raids), promoted from a plain file to the store's one-substrate the board count reads. The file is the floor; the `.jsonl` is what it climbs into, per the substrate model — not a competing home.)*
- **managed store** (`grade knowledge`, from M4) — the sorted tier the pool feeds; human sorts and decides.
- **served / external** — the project's human (serve), then outside-the-project (M5 project serve, M6 knowledge serve).

**The shelf is the intake path across the membrane — one path, two rungs.** Material from outside arrives on the **host run folder** (durable, where the operator places a repo, a transcript, a prior run's store), crosses as the **container transport mount** (clone-from; unmount it and existing clones still work, they just cannot fetch), and lands as **the run's own clone**. The host side is frequently the step before the transport side — **especially once the runner spawns clones for real**, because the two-step exists *because* there is a membrane. **Rung: the transport tier** — below the managed store, above "exists somewhere on the operator's disk." Material on the shelf is not *in* the run yet; it is positioned to be.

**Its liability, named, because it is silent:** a shelved clone is **a snapshot presented as a source**. Its remote resolves to the shelf, which makes it look like it has an upstream to check against — when the shelf itself may be months behind. Present, resolvable, plausible, wrong. *(The stale-install family: absence is loud, staleness is not.)* The mitigation is that gotcha's shape — **stamp what was placed and when**, so staleness is *readable* rather than something to detect. **And note the asymmetry:** transcripts are append-only and dated, so a stale transcript shelf is merely *shorter* — benign; a stale **repo** is *wrong*, and a run builds on it without noticing.

**A third narrative store exists and is on no rung — name it or it strands.** Besides `gather.md`/`gather.jsonl` (the pool) and the managed knowledge store, the **harness keeps its own session memory**, and nothing in this document set ever gave it a rung, an update rule, or a reader. That omission bit for real: a milestone's rung transition migrated `gather.md` → `gather.jsonl` correctly and **orphaned the harness memory**, which froze at the moment of the migration. A later cold read found those notes stopped **mid-M3** while the spine showed spiral **27** — and orientation that should have been seconds became a **three-minute reconstruction**.

Two rules follow. **(1) Orient from the spine, not the narrative.** In that failure the spine was the *only* honest artifact: `state.json` was authoritative and unambiguous while every narrative store had drifted. A cold read must start at `grade status` and treat all narrative as unverified — otherwise the fastest-looking path is the wrong one, and a session that does not cross-check simply proceeds on a stale picture, silently. **(2) The roll-forward discipline covers stores it does not know about.** "Nothing is stranded in the stage it was born in" is only enforceable over rungs that have been *named*; an unnamed parallel store is invisible to it. So when a rung transition lands, ask what *else* was recording the same narrative — and either give it a rung with an update rule, or explicitly demote it to a hint that no one is required to keep current.

The consequence for the wiring: **drain-on-teardown moves the successor-relevant fractions** (`gather.md`, the managed store) — *not* `memory.md`, which is same-clone continuity and has no successor to merge into. **load-on-spawn** hydrates a fresh clone from those fractions. So "a clone's knowledge reaches the next clone" (M4.5 criterion) means the *gather pool and the store*, specifically — the filter is part of the mechanism, not an afterthought. Draining everything (including `memory.md` detritus) would flood the successor; draining nothing is the Meeseeks failure. The right fraction is the design.

That failure, stated in these terms: **capture never fired (the clone dispelled without merging back — pure Meeseeks, learning lost on pop), so cold-read had nothing to inherit.** The two "problems" (capture didn't happen; restart lost advancement) are the **two ends of one missing wire.** The store was there; the wiring was not.

*Corollary the run proved:* the store existing does not cause self-use. It built capture, portfolio, and the command surface and then operated the *old* way for four milestones — because nothing in the flow *pulled* the new capabilities into use. Self-adoption is not a one-time event (it happened once, at the M2 spine, and stopped); it must be a property the flow enforces at every boundary. **The mechanism existing ≠ the mechanism being used.**

## Uptake is a restart; the restart is where the wiring fires

Adopting a built capability = an **agent restart** (a fresh session boots with the new commands loaded, the tool on PATH, state cold-read from disk). It is not a spiral, not an anchor — it is a restart. The human decides to adopt (at Determine); the restart enacts it. **The agent cannot restart itself** — in a manual run it must *prompt* the operator; in a runner-driven run the runner *is* the restart.

This is why milestone boundaries are restart points, not merely the adoption seam: **the boundary restart is where load-and-orient fires** (fresh criteria delivered, store inherited) *and* where drain-and-reconcile completed (last session's learnings merged). A boundary crossed *without* a restart carries stale context past the point it should reset — which is how that run confabulated exit criteria (it carried an invented bar across a boundary that should have delivered the real one) and never adopted its own tools.

- **Manual runs:** the agent prompts for the restart at each boundary (and when it ships a capability the build could run under). Porous, discipline-based — the cheap layer.
- **Runner-driven runs:** the runner makes the boundary a **mandatory respawn.** The operator's discipline stops mattering because the runner cannot forget. This is the durable fix, and it is M4.5→M6 work (the real runner).

## Continuity is stage-dependent — the mechanism climbs with the substrate

The cost of a restart is not fixed; it falls as the knowledge substrate climbs, because *what a restart can inherit from* is itself under construction. The bootstrap irony: **the stages that most need cheap restart (early, building the tools) are the stages where restart is most expensive (no store yet).**

- **M1 (planning; no store, no `grade`).** Inherited knowledge is the **sdlc itself**, unpacked into commands/skills — the "work" of M1 *is* transducing inherited method-prose into operational form, and that transduction generates new knowledge with nowhere to go but context → flat file. Continuity survives a restart only via the **ad-hoc flat file** — the sole durable thing that exists. Restart is expensive; lean on the scribble, and restart *less*.
- **M3 (`grade` partial; managed store not yet real).** Still mostly the flat file plus the earliest managed capture. Restart still lossy.
- **M5 (managed store real; roll-forward works).** A fresh session cold-reads the managed store and inherits a real chunk — restart gets cheaper. On-ready adoption becomes affordable.
- **M6 (server stage; cross-project).** Restart is cheap: a fresh session inherits the standing cross-project store. The deadlock is fully broken — *this is where dispel-merge gets real*, integrated with M1–M5 tooling (`roadmap-moonshot.md`, M6). Before M6, dispel-merge is either faked (M0–2) or built-but-unwired (M3–5).

So the flow cannot state continuity as one rule ("capture to the store, restart to adopt") — at M1 there is no store and restart loses everything. The rule is **per stage**: here is what you lean on when the store is not there yet (the flat file), and here is how the cost drops as the substrate climbs.

## Two maturity thresholds for adoption

A capability is worth adopting at two moments, for two reasons:

- **On-ready** — adopt as soon as it can do the work, *before* feature-complete. Using it early is how you find its gaps (dogfooding pressure) and how you stop operating the old way one moment longer than needed. Aggressive, early, gap-finding. (The M2 spine adoption was correctly on-ready — `grade init` worked, so adopt.)
- **On-stable** — re-adopt when feature-complete, so the build runs under the *whole* capability, not just its usable core. Consolidating, at the milestone boundary.

Both are restarts, at different thresholds. The run did *neither* after M2 — which is why it operated pre-adoption for the rest of the run.

## The verifier's helper gap (and its fix)

The pioneer run collected knowledge in M1→M4 partly because it had an out-of-band **helper process** (a continuous interlocutor holding the thread — capturing, catching drift, carrying learning forward). That helper is *incidental to how the pioneer happened to run*, not part of the method. **A verifier reproducing M1→M4 has no such helper** — it is one agent, alone, in the same pre-store phase, with neither the substrate (M6) nor the helper. It is structurally worse off than the pioneer, and the pioneer's success *masks* the gap (survivorship bias).

The fix is a **data drive passed to New-Workspace** — the verifier's container gets a persisted mount from bootstrap, so (a) its own captures survive its teardowns across M1→M4, and (b) the pioneer's captured M1→M4 knowledge can be **seeded onto the drive**, so the verifier boots with the pioneer's findings already mounted. Not a live interlocutor — the pioneer's collected thread, handed forward on a drive.

This is a **diagonal reach-back**: seen at M4.5 (the vantage that notices the verifier's gap), landed in **M0.5's provisioner collateral** (where the drive must exist to be present during M1→M4). M4.5 work, M0.5 collateral. The drive is *provisioned* at M0.5 (pure persistence — a `-v` mount, no orchestration); the runner *orchestrates over* the same drive at M4.5 (active flow-management). Same drive, two milestones, two roles.

## The thread was the merge

A closing note on why this layer is real. The design in this doc was worked out in a long continuous session — and that session *was* the mechanism it describes: a continuous mind carrying learning forward, capturing as it went, reclaiming on need. That is dispel-merge, done by hand. It worked **because it was continuous** (the advancement accumulated) **and captured** (the thread held). That run had the continuity (one session) but threw away the capture — which is why it produced a wreck where the thread produced a design.

The tooling in this doc — the drive, the runner orchestration, the capture/inherit wiring — is not inventing dispel-merge. It is building a **prosthetic for the thread**: the way to get the accumulate-forward property when you do *not* have a continuous mind to hold it (an agent that dispels, a six-month gap, a cold restart). The method's first principle stands — knowledge is the primary output, software the byproduct. This thread's primary output was the knowledge; the tooling is the byproduct that will carry that knowledge when no one is here to carry it by hand.

## Relationship to the roadmaps

`../emerge/roadmap.md` and `roadmap-moonshot.md` own the milestones (what/when, exit criteria, the arc shape). This doc owns the flow-management layer (how the built machine runs). Where `roadmap-moonshot.md`'s M4.5 section describes memory-return as writing to a persisted mount, **this doc supersedes the sufficiency of that framing**: the mount is the substrate; the runner's active orchestration over it is the work. If a sentence here seems to change a *milestone* decision, the roadmaps win and the sentence is a bug; if it deepens *how the flow across milestones is managed*, that is this doc's job.
