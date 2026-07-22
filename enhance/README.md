# enhance/ — the post-construction layer

**Version:** 0.6.11 · **Status:** conceptual overview. Read-when-reached (M4.5+) — a construction agent (M0.5→M4) reads `emerge/`, not this.

`emerge/` is the construction payload — what you read to **build the tool** (M0.5→M4). `enhance/` is **everything after the tool works**: the far roadmaps (*what/when*) and `flow.md` (*how the built machine runs*). This README is the map over all of it.

---

## The saga — one grid

The whole arc-of-arcs is **four arcs of four milestones**, each arc opened by a `.5` infra bookend. One milestone (or `.5`) per cell:

| Arc | opens with | ① | ② | ③ | ④ |
|-----|-----------|---|---|---|---|
| **Construction** — *build the tool* | **M0.5** payload + construction devspace | **M1** GDD / operating layer | **M2** grade (spine, gates) | **M3** projectServer (persona, portal) | **M4** operationalization (runner + knowledge) |
| **Moonshot** — *build & scale the ecosystem* | **M4.5** real membrane + flow-management vantage | **M5** promote → 2 | **M6** knowledge server → 3 | **M7** open portfolio → N | **M8** waves → N-coordinated, self-sustaining |
| **Life** — *bring your own real work* | **M8.5** *(provisional)* | **M9** *(provisional)* | **M10** | **M11** | **M12** |
| **Future** — *test the whole saga* | **M12.5** *(provisional)* | **M13** build the instrument | **M14** test & harden weak phases | **M15** test the human-gate negatives | **M16** the terminal trial |

Read a **row** as one arc maturing left-to-right. Read the **first column** as the `.5` bookends — the infra that stands up each arc's ground. Everything from M8.5 rightward-and-down is **provisional** (shape known, content earned only on arrival).

---

## The four arcs — what each is *for*

- **Construction (M0.5→M4) — build the tool.** Reproducible: repo + Claude, watch it build itself. The `emerge/` payload.
- **Moonshot (M4.5→M8) — build and scale the *ecosystem*.** **Ecosystem-driven, not project-driven.** The "projects" here (grade, projectServer, knowledge) are the ecosystem's *own components* assembling to N-scale — the standing servers, the substrate, the wave coordination, the self-sustaining infra. Scale backbone: **2 → 3 → N → N-coordinated.** This is *not* "bring your own project"; it is the tool building the environment it will run in.
- **Life (M9→M12) — bring your own real work.** **The only BYOP arc.** Philosophy, video, Twitch bots, game engines — the operator's actual projects, hosted on the finished ecosystem. This is where "operate the tool on real work" actually lands. The candidate technologies (MCP-shaped interop, RAG-shaped retrieval, Orleans-shaped concurrency) are *architectural-neighborhood markers* for the project-shapes here — coordinates, not milestone assignments.
- **Future (M13→M16) — test the whole saga.** The saga's verdict act (**Determine = Test**, below): build the assessment instrument (M13), test-and-harden the weak phases (M14), test the human-gate negative paths (M15), the comprehensive terminal trial (M16).

The **M8→M9 boundary** is infrastructure → payload, and it is why M8 must be *self-sustaining* ("stops needing the operator to drive or tend it"): so the operator is freed to do the real BYOP work at Life.

---

## The fractal — a rhyme, not an equation

The loop **G**ather → **R**esearch → **A**ct → **D**etermine (**+E** at the seam) recurs at three scales: the **spiral** (gate-bearing operations the spine enforces — canonical), the **arc** (milestones as phases: M1=G, M2=R, M3=A, M4=D), and the **saga** (arcs as phases: Construction=G, Moonshot=R, Life=A, Future=D). Each level's *phase* is the next level down's whole *loop*.

**It is a rhyme, not an equation.** A phase word keeps its mechanism only where that mechanism is nameable in the scale's own domain (e.g. saga-Gather = *stand up the site, install the plant* — Construction builds the tool you build *with*). The fractal predicts **role** (position → phase-role), not **property** (position → specific mechanism). Interpolate between built milestones; treat extrapolation past the last built one as hypothesis, not fact. Do not let the rhyme dilute the spiral-level definitions — those are load-bearing.

Three clarifications the fractal forced, worth pinning:

- **Determine *is* Test.** Testing — subjecting the finished thing to trial and judging what it reveals — *is* Determine's mechanism. f2p/p2p are **not** testing; they are Research/Act operations that merely *use test files* (the red test *specifies*; the green *proves the build matches spec*). Neither judges against reality — that is Determine. This is why the saga's Determine act (M13–M16) is a test act.
- **+E is never a milestone.** Evaluate is the human stepping out to ask *is this process serving me* — assessment, not construction. It cannot be a `.5` (a bookend *builds*, which is Gather). It has no scheduled slot at any scale; it lives in the person, between the loops.
- **The `.5` bookend is Gather for the next arc**, not +E. It stands up the operational ground the next arc runs on (M0.5 → construction, M4.5 → moonshot, M8.5 → life). The featureset-readiness check near a `.5` is an *exit gate on the transition*, not the +E.

---

## The diagonal — one strand, across milestones

A milestone's title names a pass's **center of gravity**, not a component built in isolation. A single spiral advances several features a notch; a feature *matures across the spiral sequence* (pre-work → MVP seed → accretion → feature-complete). And a milestone often invests in collateral **owned by another milestone** — that reach-back is the diagonal (e.g. M4.5's flow-management fixes land in M0.5's provisioner and every milestone's boot).

The area × milestone grid reads the cross-cut — each strand of the work maturing across milestones, with diagonal reach-backs marked. The construction arc:

| | Scripts (PS) | Docs (SDLC) | Structure (GDD) | Tooling (grade) | Project | Operational | Infra |
|--|--|--|--|--|--|--|--|
| **M0.5** | adapt for SDLC | basic | — | — | — | — | devspace |
| **M1** | non-root | emergent | operating layer | — | — | — | — |
| **M2** | tmux | repeatable | one-pagers, tooling | grade born; self-adoption seam | — | — | — |
| **M3** | kickoff | reliable (?) | roadmaps | persona split, routing | FE lite (board, funnel, serve) | — | — |
| **M4** | bug-fix | optimization | .5 releases, installer | expand PS; knowledge *(lite)* | runner (fake-host) | pending-gate queue | — |
| **M4.5** | **drive** *(→ M0.5)* | blindspots; Arc & Saga | (moonshot split) | **runner → active orchestrator** | criteria-on-boot *(→ each)* | flow-management vantage | real membrane |

Read **down a column** = one strand maturing (Scripts: base → non-root → tmux → kickoff → bug-fix → drive). Read **across the M4.5 row** = the diagonal: it spreads reach-backs across nearly every column, which is why M4.5 is a *vantage*, not a component.

### The per-arc grids — the merge-mechanism ladder

Each post-construction arc has its own area grid, and the **first two columns track the kage-bunshin merge-mechanism maturing across the arcs** (the spawn-inherit side and the dispel-merge/vantage side of `flow.md`):

- **Column 1 — the spawn-inherit side:** **Bootstrap** (moonshot) → **KageMeeseeks** (life) → **KageMeeseeks++** (future). From a fresh spawn that merely *inherits* what's on the drive, to a full shadow-clone that inherits the standing cross-project store, to the matured form.
- **Column 2 — the dispel-merge / infra side:** **Vantage** (moonshot) → **Advantage** (life) → **Advantageous** (future). The flow-management vantage matures from *a place you look from* (M4.5 sees the flow) to *an edge you hold* (the merge operates for you) to *fully paying off*.

The remaining columns are the arc's own strands, coming online one per milestone (the diagonal staircase). The **moonshot grid**, grounded in `roadmap-moonshot.md`:

| Milestone | Bootstrap | Vantage (Infra) | Substrate (server/registry) | Knowledge (3rd project) | Portfolio (open-N) | Coordination (waves) | (→ Life) |
|-----------|-----------|-----------------|-----------------------------|-------------------------|--------------------|-----------------------|----------|
| **M4.5** | inherit-spiral | Dispel-Merge; real membrane | — | — | — | — | — |
| **M5** | inherit local store | drain-to-mount (collector) | promote → standing server; Tier-1 registry (2-as-2) | — | — | — | — |
| **M6** | inherit cross-project (born-knowing) | dispel-merge *real* (integrated M1–5); ratify-up | server holds 3 | heavy tier; roll-forward completes; 3rd independent | — | — | — |
| **M7** | inherit N-project | (matured) | registry N + status | cross-project aggregation surfaces | open to arbitrary N; Knight surfaces; WPF | — | — |
| **M8** | (mature) | clock-driven | (holds N) | (portfolio store) | populated, mixed-state | waves over portfolio; self-maintain | — |
| **M8.5** | *(→ KageMeeseeks)* | *(→ Advantage)* | — | — | — | — | stand up Life ground |

Column 1–2 cells are grounded in `flow.md` (the merge mechanism, which is crude early and real from M6); columns 3–6 are grounded in `roadmap-moonshot.md`'s scale backbone (2 → 3 → N → N-coordinated) and three-tier storage. The staircase shows each strand coming online at its milestone and maturing rightward-and-down. **These are best-guess from the docs — the further-right cells (M8) are the least pinned.**

---

## The flow conclusion — persistence is not management

The load-bearing result of a pioneer run's post-mortem: **a drive is not enough.** A persisted mount makes knowledge *survive* teardown; it does not *manage the flow*. The store is passive — a medium, not a channel; a channel *moves* things. The two moving operations — **capture-on-dispel** (drain-and-reconcile on teardown) and **inherit-on-spawn** (load-and-orient on boot) — are the wiring, and they are the **runner's** job, because only the runner sits at both ends of the clone lifecycle.

Wired, the store becomes a **poor-man's kage-bunshin merge-channel**: it converts a Meeseeks (spawn, work, pop, *forget*) into a shadow clone (spawn, work, *merge-back*, next-one-inherits). Unwired — the failure that produced this layer — capture never fires, so a restart inherits nothing, so the run stays single-session and never adopts its own tools. **The mechanism existing is not the mechanism being used**; the flow must *pull* adoption at every boundary. Full detail in `flow.md`.

---

## Where things live

- **`emerge/`** — construction payload (M0.5→M4): sdlc, agent-guide, engineering-constitution, tooling, projectServer, runner, **roadmap.md** (construction), templates, side-quests.
- **`enhance/`** — post-construction: **`flow.md`** (how-it-runs) and **`roadmap-moonshot.md`** (M4.5→M8) are native residents; **`roadmap-life.md`** and **`roadmap-future.md`** are borrowed here until each gets its own home.

---

## Appendix — Life and Future grids (provisional)

These are the per-arc grids for **Life (M9–M12)** and **Future (M13–M16)** — scaffolds, not fills. Only the merge-mechanism ladder (columns 1–2) is anchored at the `.5` bootstrap rows, because that through-line is designed in `flow.md`; the arc-content columns stay `(TBD)` **on purpose** — Life and Future are provisional (shape known, content earned only on arrival), and filling them now would be the extrapolation-as-fact antipattern. Fill each when its arc is reached.

**Life (M9–M12) — the BYOP arc.** Bring your own real work onto the finished ecosystem.

| Milestone | KageMeeseeks | Advantage (Infra) | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) |
|-----------|--------------|-------------------|-------|-------|-------|-------|-------|
| **M8.5** | inherit-store (shadow-clone real) | merge-live (the edge operates) | — | — | — | — | — |
| **M9** | (TBD) | (TBD) | (TBD) | — | — | — | — |
| **M10** | (TBD) | (TBD) | (TBD) | (TBD) | — | — | — |
| **M11** | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | — | — |
| **M12** | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | — |
| **M12.5** | *(→ KageMeeseeks++)* | *(→ Advantageous)* | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) |

**Future (M13–M16) — test the saga.** Determine = Test, at saga scale.

| Milestone | KageMeeseeks++ | Advantageous (Infra) | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) |
|-----------|----------------|----------------------|-------|-------|-------|-------|-------|
| **M12.5** | inherit-full (matured) | merge-native (fully pays off) | — | — | — | — | — |
| **M13** | (TBD) | (TBD) | (TBD) | — | — | — | — |
| **M14** | (TBD) | (TBD) | (TBD) | (TBD) | — | — | — |
| **M15** | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | — | — |
| **M16** | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | — |
| **M16.5** | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) | (TBD) |

The ladder read across all three arcs: **Bootstrap → KageMeeseeks → KageMeeseeks++** (spawn-inherit maturing) and **Vantage → Advantage → Advantageous** (the flow-management vantage becoming a held, paying-off edge). The `.5` anchor cells trace the merge-mechanism; everything else is earned on arrival.
