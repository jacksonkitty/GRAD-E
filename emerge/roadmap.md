# GRAD+E — roadmap

**Version:** 0.6.11 · the milestone arc, the version model, the planning hierarchy

The milestone arc, the version model, and the planning hierarchy. The per-run spiral sequences are *derived from the spec's build sequences* (the way M2 walked `tooling §7`); a run derives its own units and names its anchor-forming calls for ratification at the boundary. **The anchors are the human's to form** — this file gives the arc and the load-bearing ordering, not sized spirals.

This file carries the **shared frame** (the two-arc shape, exit criteria, the version model, distribution) and the **construction arc** in detail. The arc past construction — the M4.5 bridge and the moonshot milestones M5–M8 — is detailed in **`../enhance/roadmap-moonshot.md`**.

---

## The shape: two arcs, each bracketed by infra bookends

The work divides into **arcs** (four integer milestones each) bracketed by **`.5` infra bookends**. A `.5` stands up the devspace an arc runs *in*; the integer milestones *do the work* on it. Two arcs are confirmed; a third is a door left open, not walked through.

- **M0.5** (infra) → **M1–M4 construction arc** → **M4.5** (infra / bridge)
- **M5–M8 moonshot arc** → **M8.5** (infra / bridge, *provisional*) → **M9–M12** (*provisional third arc, unnamed*)

The two arcs differ in kind:

- **Construction arc (M1–M4) — reproducible by anyone.** Repo + Claude → watch the tool build itself. The clean-room proof that the method induces the intended behavior from spec alone.
- **Moonshot arc (M5–M8) — ecosystem-driven, irreproducible.** Build and scale the *ecosystem* itself. The "projects" here are the ecosystem's own components (grade, projectServer, knowledge) assembling to N-scale — not the operator's outside work. (Bringing your own real projects onto the finished ecosystem is the **Life** arc, M9+; the author's ecosystem instance is Flux.) It can't be reproduced — a real project flows on (Heraclitus), so you can't step in the same one twice. This arc is *build*, not *proof*; repeatability was never available here, and that is fine. *(Detailed in `../enhance/roadmap-moonshot.md`.)*

And in **connecting thread**:

- **Construction = containment.** Inner-to-outer shells (spine → server → runner → surface); each outer milestone adds *reach*, never correctness.
- **Moonshot = integration.** Components come online and wire into a living ecosystem; each milestone is *a connection made*. "Done" is the ecosystem connected and self-sustaining — the north star (*past Meeseeks-mode into an actual ecosystem*), not an outermost shell wrapped.

---

## Arc exit criteria

An arc's exit criterion is its **core deliverable achieved**, stated at the level of what the arc is *for*. Sample counts, closed gaps, and live proofs are **evidence used to judge** the criterion is met — not the criterion itself. (Stating evidence as criteria makes them drift with current concerns instead of anchoring to purpose.)

- **M0.5 (infra) — met.** The construction devspace exists: the workspace-provisioning script and the initial sdlc agent docs, synthesized from the Spec2Code + TDD + Spiral design work.
- **Construction arc — the tool works.** The GRAD+E machine is built and runs the method end-to-end: the spine (invariants + gates), the projectServer (portal + funnel + store), the runner (drain + lifecycle), the funnel (Gather → Groom → pool → verdict). *Evidence:* clean-room reproduction across more than one sample; no latent walkthrough-completeness gaps; the capabilities proven live, not only unit-proven.
- **M4.5 (bridge) — enough for M5.** The moonshot devspace exists: the real container membrane, local memory-return, and the operational flow understood soup-to-nuts — **and the flow is *managed*, not merely persisted** (a clone's knowledge reaches the next clone, not just survives teardown). Held to *enough that M5 can occur* — early milestones are allowed to be immature; they crisp up as later runs go deeper. *(The full criteria list is `../enhance/roadmap-moonshot.md`, M4.5 exit criteria.)*
- **Moonshot arc — the ecosystem self-sustains.** grade + projectServer + knowledge integrated, running cross-project waves, reachable through alternate surfaces, maintaining itself. GRAD+E (G/R/A/D; `+E` may still be maturing) mature or clearly on the way. *Evidence:* the operator's portfolio substantially built — assessed near the end as achievable by M8 or extending toward M12.
- **M8.5 / M9–M12 — provisional.** Criteria defined if and when the third act is named.

Note the symmetry: the construction arc exits when *the tool works*; the moonshot arc exits when *the ecosystem self-sustains* — the same criterion, one scale up. (The criteria for M4.5 and the moonshot arc are stated here so the frame is complete in one place; their substance is `../enhance/roadmap-moonshot.md`'s.)

---

## Milestone exit criteria — the flow closes at earned clarity

Arc exit is *the deliverable achieved*. A **milestone's** exit is narrower and it follows directly from the method's purpose (knowledge first; clarity earned by working, not front-loaded — see the README): **at each milestone, the whole loop must run end-to-end through the layers built so far, with each surface at the clarity that milestone has earned for it.**

Two things this is *not*:

- Not "every surface is finished." A surface is **anemic** at early milestones — a plain button, a raw id field, one hard-coded case — and that is correct, not a defect. Anemia is a surface at its current notch; the diagonal will raise it.
- Not "every surface is at its final clarity." The bar itself climbs. You cannot hold M1 to a clarity M1 has not reached — early looseness is *honest*, and each spiral both advances a feature and sharpens what its next notch is. Expansion and clarification are the same motion.

So a milestone **fails its exit** in exactly two ways, and both are real defects (unlike anemia):

- **A lagging surface** — one feature still at a *prior* milestone's notch when this milestone's flow needs it higher. The diagonal skipped it.
- **A broken loop** — every surface at-notch, but the notch is too low for the flow to *close*: a place the loop cannot cross at any fidelity the milestone provides. (Distinguish this from operating a layer *below its designed path* — e.g. running the loop without the runner, which is a thin operator path, not a broken milestone.)

The test, in one line: **can a human complete the whole loop with what is built, at this milestone's earned clarity, without dropping below the milestone's own surfaces to finish a step?** If yes, the milestone's flow is complete-for-its-notch, however anemic. If a step can only be finished by hand-editing state or dropping to a lower layer the milestone was supposed to provide, that step is a lagging surface or a broken loop — and the milestone is not done.

---

## The construction arc (M1–M4) — inner-to-outer, the tool builds itself

Each outer milestone adds *reach*, never correctness. "Surfaces last" means the rich native client is finished last — each milestone ships the **functional surface** of what it builds, as part of itself (`sdlc §7` crit-shape; the portal grows feature-by-feature, `projectServer §7`).

Every milestone below is walked by the **spiral method** (`sdlc` §3–5): a run derives its own spirals, does the risky part first, builds a **walking skeleton** before hardening, and closes each spiral through **f2p / red→green → required-refactor → verify** with the human forming and Readying the anchors. This procedure is the *same one the moonshot arc uses* — the arcs differ in thread and scale, not in how a milestone is incrementally built.

- **M0.5 — the GRAD+E payload + the construction devspace** (infra bookend; the **human's** milestone — *this repo*). GRAD+E is a domain-general self-organization method (Gather→Groom→Research→Act→Determine+Evaluate). Making the payload *is* the milestone; the design work is the deliverable. Plus the devspace the arc runs in: the workspace-provisioning script and the foundational sdlc docs. **Including a persisted knowledge mount** — the provisioner attaches a host-side data volume that outlives any container, because `grade knowledge` is required to write "on a persisted path by contract" (`tooling §2`) and *nothing satisfies that contract unless the mount exists from the first run.* It is plain persistence — a volume, no orchestration — and it is seedable, so a run can boot with prior captured knowledge already mounted. **Why it belongs this early:** the knowledge substrate does not become real until M4 (managed) and M6 (server), so a run reproducing M1→M4 has *no* durable place to put what it learns unless the mount is there from M0.5. A first-time run has a human alongside it to catch what would otherwise be lost; a later reproduction does not — it is alone in exactly the stretch where the substrate is thinnest. The mount is what makes that stretch survivable, and it is cheap enough that omitting it is never worth the argument. *Infra, not method — ungrouped from M1–M4.*
- **M1 — GDD** (the agent specializes the method to software). **GDD = GRAD+E + the software machinery** (spec+tests, f2p/p2p, gitflow, the software verdicts). The agent materializes the operating layer — skills, templates, glossary — *from* the payload.
- **M2 — `grade`** (the dotnet tool / the spine). State-access → spine → lint → control surface **(both legs: the CLI verbs and `grade serve`, serving the static seed page from birth — the FE root)**. The method stops being followed and starts being *enforced*. **Exit includes installation:** the tool packed and installed so bare `grade <verb>` is the literal invocation shape. *The spine actor-check and block-registration state are load-bearing from M2 — the spine refuses an agent-actor at every human gate, any leg, from birth.*
- **M3 — projectServer proper** (the portal FE + the off-git store floor + registration; `grade serve` itself arrives with M2's control surface). Read-only portfolio view → persona/auth split (structural, before control) → control routing → **the portal FE** (the board over the portfolio view; open/verdict control surfaces) → **the funnel surfaces as criteria** (`projectServer §9`: *a human can jot an observation from any portal view in one gesture and see it counted; a human can promote it to the bench, accumulate shards onto an anchor, link a blocked-by edge, and mark it Ready*) → **registration** (*a human can add and remove project roots, and the board shows them*) → store floor (kept minimal). **The FE is an exit deliverable, not deferred** — every criterion takes the human-facing shape of `sdlc §7`, which a JSON response cannot satisfy.
- **M4 — operationalization** (the runner, **"as if there were a runner"**) **+ `grade knowledge` local capture**. *(Knowledge roll-forward: the managed `grade knowledge` stage ingests whatever the ad-hoc-file stage captured — one store, human sorts and decides, agents submit against the "next clone would need this" bar.)* The runner's *behavior* — block/resume, selection over a queryable store, the serial walk, resume-onto-moved-base routing, the teardown gate — built against a container **abstraction**. Real `docker` orchestration is deferred to a real host (the proof ceiling is codified into the milestone, not a shortfall). The dense-interconnection center; built as one walking skeleton (store hardened *to what the selection query reads*). **Plus the runner's human surface: the pending-gate queue, in the portal** — which project is parked at which gate (at most one per project — the self-throttle made visible), *a human can see the queue and answer a queued gate from the portal*. **Plus `grade knowledge` — the local-capture floor** (file-first, on a **persisted path by contract**, continuous-deposit as the agent works). This is the overdue first-class capability the method's own documents name and prior arcs hand-substituted (the human as manual accumulator); its scope here is *local capture*, not publish-to-standing. M4 closes when a human can see and clear the queue through the portal and the agent can capture knowledge locally into the store (**submit only** — the agent writes to the pile; there is **no promote path and `ratified` is not reachable at M4**, so nothing can self-promote by construction; the human sort surface and its actor-check land at M6 with the first consumer of ratified knowledge — `../enhance/roadmap-moonshot.md`).

> **The boundary M4 stops at (the information-flow ladder).** Information escalates through homes, and *only a fraction crosses each wall* — most correctly dies at the rung it landed on: **context** (the clone's, dies with it) → **file** (ambient, agent-owned: `memory.md` for same-session `--resume` continuity, `gather.md` as the rough-typed intake pool for tasks/work-items that Groom shapes into spirals and `grade knowledge` *raids* for its findings-fraction) → **managed store** (`grade knowledge`, M4 — the sorted tier the file rung feeds) → **served surface** (`grade serve`, the portal — *this project's human*) → **external** (M5+). **M4 owns the ladder up to and including the in-grade served surface.** `grade serve` here is grade serving *itself* — the portal onto its own state. The push across the process boundary to a *separate* server project (projectServer as its own deployable) is **M5's**, and the cross-project knowledge serve is **M6's**. M4 must not reach for the external wall; naming where it stops is what gives M5 a clean thing to pick up.

### M4 exit criteria — and why the arc's are read here too

**Read this before claiming M4 is closeable; do not derive it.** A run that reaches M4 without an explicit criteria list *will* reverse-engineer one from what it happened to build, and that list passes by construction. The criteria are here, they are given, and they are stated as observable human-facing properties (`sdlc §7`) — never as mechanisms.

**M4 closes when all of these are demonstrably true:**

1. **A human can see the pending-gate queue in the portal and answer a queued gate from it** — which project is parked at which gate, at most one per project.
2. **A human can see the knowledge this milestone's own work captured**, in the store, on the persisted path — captured *as the work happened*, not reconstructed at the end.
3. **Nothing is stranded in the prior stage.** Whatever the ad-hoc-file stage captured is present in the managed `grade knowledge` store — the roll-forward this milestone owns (see *A feature climbs its substrate*, below). A managed store that only holds what was written *after* it existed has not done its milestone's job.
4. **The whole loop closes end-to-end at M4's earned clarity** — a human can complete a full spiral through the layers built so far without dropping to a lower layer or hand-editing state to finish a step (the milestone exit discipline above). Anemic surfaces are fine; a lagging surface or a broken loop is not.
5. **Every machine gate this milestone claims is proven live** — fired against a synthetic-but-real buildable project through the installed tool, not by unit test plus reasoning (below).

**M4 is the construction arc's Determine.** The arc runs M1=Gather, M2=Research, M3=Act, **M4=Determine** — so closing M4 is not only a milestone close, it is the arc's verdict. **Read the *Arc exit criteria* section above when you reach M4**, and judge the construction arc against it (*the tool works* — the machine built and running the method end-to-end, with the evidence that criterion names). Two questions land at the same boundary and both must be answered:

- *Is M4 done?* — the five criteria above.
- *Is the arc done?* — the construction-arc criterion, judged on the assembled artifact.

The milestone **walkthrough** (`sdlc §7`) is where both are checked against the built thing all at once, not inferred from the per-spiral verdicts that accumulated along the way. If the arc criterion is not met while M4's own are, say so plainly — an honest "M4 closes; the arc does not yet" is a legitimate and useful outcome, and it is what the M4.5 bridge exists to absorb.

### Two disciplines the arc owes (learned from prior runs)

- **Machine gates are proven live, not reasoned.** A machine-gate exit criterion is proven by firing the gate against a synthetic-but-real buildable project through the installed tool — not by a unit test plus reasoning. A gate proven only by unit test is an unproven gate. *(The milestone that builds a gate cannot fully dogfood it; the first live fire is necessarily the next milestone — an expected boundary condition to flag, not a hidden gap.)*
- **Test doubles assert on their arguments.** A fake must capture and assert the arguments it receives; a fake that ignores an argument cannot catch a bug in that argument.

### A feature climbs its substrate — and each stage ingests its predecessor

Knowledge capture is the clearest case of a rule that holds for any feature whose *storage* matures across milestones: **the feature exists from the start; its substrate climbs one stage per milestone; and each milestone that introduces the next stage is responsible for rolling the prior stage's data forward into it.** Nothing is stranded in the stage it was born in — the migration-forward *is* part of implementing the new stage.

For knowledge specifically, the climb is three **stages** across two arcs (distinct from the storage model's Tier-1/2/3, which numbers by machine-scope, not by maturity):

**Stage 1 — Ad-hoc local file.** an agent scribbles observations to a file in its own context. The crudest capture; exists as early as an agent runs at all.
**Stage 2 — Managed by `grade knowledge`.** the tool owns the store: one pile, captured cheaply, the **human sorts and decides** what each item is (noise / finding / work), and agents may *submit* against a criterion (roughly: *would the next clone re-derive this painfully if it weren't written down?* — durable, non-obvious learnings; not transient state, not what's re-readable from code). This is the **managed stage, due at M4** (`grade knowledge` local capture), and when it comes online it **ingests the ad-hoc-file stage** — the prior scribbles roll forward into the managed store.
**Stage 3 — Lives on the server.** the standing, cross-project, durable store. This is the **server stage, M5-tail into M6** (`../enhance/roadmap-moonshot.md`); when it lands it **ingests the managed stage**.

The discipline each milestone owns is only *its* roll-forward — no further. M4 rolls ad-hoc → managed; M5/M6 rolls managed → server. Don't build Stage 3 early (that is speculative generality); do make sure the stage a milestone *does* introduce ingests its predecessor, so the loop stays complete and no gathered data is lost when the substrate matures. (This is one feature's expression of the milestone exit criterion above: knowledge is *in* the loop, so knowledge-lite must be complete enough — capture **and** the roll-forward — that the loop closes through it at each milestone, however anemic.)

---

## What comes next — the bridge and the moonshot (`../enhance/roadmap-moonshot.md`)

The construction arc ends at M4. Everything past it is detailed in **`../enhance/roadmap-moonshot.md`**:

- **M4.5 — the bridge**: both banks — finish the construction arc's infra *and* stand up the flow-management layer (M4.5 is the first vantage that can see the whole construction flow, so it manages it — the active-orchestration layer is detailed in `../enhance/flow.md`; the persisted mount is substrate, the runner's drain/load orchestration over it is the work). The real container membrane, local memory-return, and the operation narrated end-to-end land here, and the moonshot devspace is stood up. The **featureset-readiness check** rides here: every looped feature's lite form confirmed present at end-of-M4, holes made conscious rather than discovered mid-climb.
- **The moonshot arc (M5–M8)**: the scale progression **2 → 3 → N → N-coordinated** — promote the execution system (M5), add the knowledge store as a third project (M6), open the portfolio outward with the native surfaces (M7), full waves + self-maintenance (M8).
- **The product family (Flux)** — the author's instance of the moonshot, and the client-surface names.

The frame stays here: the two-arc shape, the arc exit criteria, the milestone exit discipline, the version model, and the distribution ladder above govern both arcs.

---

## The version model

- **`0.6.x`** — construction-arc runs. Each provisions a container, reads the payload, builds the arc, reports; its *findings* come back, its *code* is disposable. Several may occur — additional samples of a non-deterministic process buy confidence and code diversity, not waste.
- **`0.7`** — the moonshot begins: the **first real M5 operation** past the construction arc. Crossing into the moonshot arc *is* the 0.7 boundary.
- **The harvest** — when the operator wants the repo to offer the *formal tool* (build/install from a canonical `src/`), the best-proven implementation of each component across the named runs consolidates into that tree. This is triggered by wanting mode-2 distribution, not a fixed ceremony; taking one good run's build forward is sufficient short-term.
- **The axis:** construction (`0.6.x`) → moonshot (`0.7+`) → alpha `0.8` → beta `0.9` → release `1.0` → post-1.0 **use** (real portfolios). Milestones (`M-`) are *construction and moonshot* and run out; alpha/beta are *maturation phases*, not milestones; 1.0 ends the bootstrap era. **Superlinear milestone growth is a pre-v1.0 property only**; after v1.0, load tracks the actual work, which is sparse.

---

## Distribution — three modes (a maturity ladder)

The repo's front door is a mode-selector; the same artifact at three distances, none blocking the others.

- **Mode 1 — run the construction arc** (repo + Claude → watch it build itself). The pedagogical/proof mode; self-hosting is the proof the method is real. This is the only mode that *builds*; its onboarding continues into the moonshot (the arc's second chapter). Everyone else *consumes* the output.
- **Mode 2 — build/use the formal tool** from the canonical `src/`. The practitioner mode: install `grade`, operate it on your own work. *This is where the harvest earns its place — the repo needs a canonical tree that isn't a disposable run's output.*
- **Mode 3 — `dotnet tool install`** (and, someday, a pre-provisioned container image). The consumer mode: the tool on your PATH, zero repo interaction.

---

## The planning hierarchy (nests like the shells)

**spiral < milestone < version < wave.** Within one product, spiral→milestone→version. **Wave** sits above, *cross-tower*: you **create** a wave and add milestones across projects into it — the synchronized release train across the product family. It is **dormant until multi-project** and **wakes at the M5/M6 expansion** (`../enhance/roadmap-moonshot.md`), where single-project becomes portfolio: M5 unlocks the wave as a structure; M6 operates it (the runner drains cross-project). In a single product it is invisible. Defined now, operated when scale forces it.

---

## Reference — one run's realized arc

One run's realization, kept for reference; a future run derives its own spirals from the same spec sequences. It walked **M0 bootstrap → M1 operating layer → M2 spine (state-access → spine → lint → control surface; wire-open collapsed) → M3 project-server (portfolio view → persona split → control routing → `grade serve` → store floor) → M4 operationalization (`grade blocked` → block/resume → selection+store → the walk → resume-routing)** — 14 spirals, 148 tests, 0 warnings, provable red→green per spiral, stopped at the groomed M4→M5 edge.
