# GRAD+E — Overview

**Version:** 0.6.16 · the map over the document set

Read this first. It owns nothing in detail; it exists so the other documents make sense together — what each is, how they nest, what order to build them in, and the cross-cutting truths.

GRAD+E is a lightweight software-development lifecycle for a solo developer with many projects and long gaps between touching them. It blends three older ideas, each for one gift: **Spiral** (do the risky, unknown part first), **Spec-driven** (work begins from written intent — *not* the folders-of-markdown ceremony), and **TDD red/green** (testing builds knowledge about the system; a test proves a claim). Its point is to **get things done**; its one extra concern is **continuity** — enough written down that a project abandoned for six months stays restartable.

---

## The layers are nested shells

Not peer deliverables — nested layers, each wrapping the one inside it, each more optional, each outer one adding **reach, not correctness**.

```
┌─ runner ──────── orchestration ACROSS containers (outside the agent) ─ most optional
│  ┌─ projectServer ─ the method at SCALE (many projects) ──────────────
│  │  ┌─ tooling ──── the method ENFORCED (one project) ───────────────── optional
│  │  │  ┌─ sdlc ──── the METHOD itself (follow by hand) ───────────────── not optional
│  │  │  └──────────────────────────────────────────────────────────────
│  │  └─────────────────────────────────────────────────────────────────
│  └────────────────────────────────────────────────────────────────────
└───────────────────────────────────────────────────────────────────────
```

- **`sdlc`** — the method. Usable with a notebook and git. The only **non-optional** layer; it *is* the SDLC.
- **`tooling`** — wraps the method: mechanizes the transitions so it's *enforced*, not merely followed. One project.
- **`projectServer`** — wraps the tooling: aggregates and surfaces what the per-project tools do, across many projects; owns the off-git store.
- **`runner`** — wraps the lot: stands up and tears down the isolated container a spiral runs *inside*, across projects, **outside the agent**. The spiral is unaware of it. It *consumes* `projectServer`'s surfaces; it never wraps enforcement the inner lacks.

**The nesting's defining rule:** an outer shell may never add enforcement or tracking the inner lacks. If it does, it's forking, not wrapping. `projectServer` surfaces and routes; `tooling` enforces; `sdlc` defines.

---

## The document set

| Doc | Owns | The test it must pass |
|---|---|---|
| **`overview.md`** | this map: nesting, roles, build order, the launch prompt, loose ends | — |
| **`roadmap.md`** | the milestone arc, the version model, the planning hierarchy — **the single authority for what each milestone builds**; the shared frame + the construction arc | *A newcomer can trace construction → moonshot and place any milestone; overview and side-quests point here rather than restating it.* |
| **`../enhance/roadmap-moonshot.md`** *(in `enhance/`)* | the arc past construction — the M4.5 bridge, the moonshot milestones (M5–M8), the product family | *The construction arc and every adopter path stand without it.* |
| **`../enhance/flow.md`** *(in `enhance/`)* | the flow-management layer — how the built machine *runs* as a flow: capture-on-dispel / inherit-on-spawn, the runner as active orchestrator, uptake-as-restart | *Persistence is not management; a drive is not enough.* |
| **`../enhance/README.md`**, **`../enhance/roadmap-life.md`**, **`../enhance/roadmap-future.md`** | the saga overview (four-arc grid, the fractal-as-rhyme, the diagonal) and the far arcs M9–M16 | *A construction agent never opens these.* |
| **`sdlc.md`** | the method: the funnel, the loop, spiral types, the size rule, numbering, gate policy, testing-builds-knowledge, continuity | *You could follow it with a notebook and git.* |
| **`agent-guide.md`** | how the agent must behave; the handoff doc | *It constrains the agent's conduct, not the method or the code.* |
| **`tooling.md`** | the CLI/.NET tool: state-access, the spine, lint, the skill/command/spine form split, the gate-policy engine, scaffolding, bootstrap | *It only enforces what `sdlc` decided — never decides the method.* |
| **`projectServer.md`** | the web service: portfolio view, human-only control, gate-policy + Groom/Determine/Research-Act gate surfaces, the off-git store, its clients | *Remove it and every single project still works.* |
| **`runner.md`** | the orchestration layer: the container-lifecycle membrane, block/resume, selection, the flows — runs spirals across projects/containers, **outside** the agent | *Remove it and you run spirals by hand in a container; every project still works.* |
| **`brownfield.md`** | adopting the method into an existing codebase: declared absence, p2p-unverified/quarantined, intent-on-contact | *It never fabricates intent onto inherited code.* |
| **`engineering-constitution.md`** | craft standards (the four-tier classification, principles, C#) — what good *code* looks like | *Orthogonal to the nesting; applies inside every Act.* |
| **`grade-onepager.md`** | the **general method** on one page — funnel, loop, gates, verdict, principles (domain-general; no software specifics) | *Fits on one page; no tooling.* |
| **`gdd-onepager.md`** | GRAD+E **specialized to software** on one page — spec + tests, gitflow, the f2p/p2p lifecycle | *The software dialect; pairs with `grade-onepager`.* |
| **`templates.md`** | optional starting shapes (vision, work-item, ADR, loop-prompt) — used when warranted | *Optional and coarse; never per-spiral.* |
| **`side-quests.md`** | the deferred / beyond-present-human register — the native desktop client, hard-trust auth, standing service, store uplift | *The core stands without every entry in it.* |

All the docs above exist as specs; `tooling`, `projectServer`, and now `runner` have all been built and proven in clean-room runs — `tooling`/`projectServer` across the early inner-to-outer runs, and `runner` built to a walking skeleton across a full inner-to-outer arc. The method set is at v0.6.11 (the constitution versions independently, at its own v0.1).

*(A run-by-run evidence log is kept as a local companion and is read into clean-room runs as payload; it is deliberately **not** part of the published set — the published docs are meant to stand on their own.)*

---

## Who does what (the runtime roles)

Cuts across all layers, so it lives here. Every past failure was one role doing another's job.

- **Agent** — *does the work*: writes specs-to-build-from, tests, code; investigates; reports; *proposes* verdicts.
- **The tool (spine)** — *enforces*: owns per-project state; refuses illegal transitions.
- **The human** — *judges*: turns mess into something loopable (the funnel); authorizes opening a spiral; renders the verdict.
- **`projectServer`** — *optional* human flow coordinator + off-git store across projects: hosts the funnel (Gather/Groom) and verdict (Determine) surfaces, owns the **off-git** store (ideas, backlog, parked handoffs — file-first), and **routes** git-effecting actions to the spine (never the agent's). It writes its own off-git store; it never writes a project's git. Remove it and the file-direct clients (the CLI and the native desktop client — `side-quests.md`) and the whole method still work — you lose only the web view and uplift conveniences.

Let the agent do what the spine should enforce → "the gates don't gate." Make the human do what should flow → unbearable wall-clock. Both happened.

---

## Build order (forced by the nesting)

1. **`sdlc` stabilizes first.** An inner layer must be stable before the outer wraps it — past builds stalled mechanizing a spec that was still moving. Freeze a version before wrapping it.
2. **`tooling` gets one project flowing.** Port the proven spine + atomic state-access into the flowing control surface; wire spiral-open authorization end to end.
3. **`projectServer` wraps many.** Read-only portfolio view first; control endpoints only after the agent/human auth split is designed.

Value arrives in that order too: a stable `sdlc` is useful by hand today; `tooling` makes one project enforceable; `projectServer` earns its place once several projects exist to aggregate.

---

## The version roadmap — construction, maturation, release, use

Three axes had been blurred and are worth separating, because they answer different questions:

- **Milestones (`M-`) are *construction*** — they build the nested shells. **`roadmap.md` owns the milestone arc** — which milestone builds what, the arc boundaries, the infra bookends, and the version model. It is the single authority; this document points at it and does not restate it.
- **Phases are *maturation*** — not milestones, a different kind of work: **0.8 alpha** (the whole system exists but is rough, exercised on real work), **0.9 beta** (hardening), **1.0** (the bootstrap era ends).
- **The version number** runs through both: **construction → alpha 0.8 → beta 0.9 → release 1.0 → post-1.0 *use*.**

**Superlinear growth is a bootstrap property, pre-v1.0 only.** Each milestone lands into a denser web than the last *because the web is what you're constructing*; once the shells are built, that ends.

**Where the construction arc stands:** M1–M4 are complete and were rebuilt from this spec by two independent clean-room runs. What follows — the moonshot arc, its scale progression, and the bridges between arcs — is `../enhance/roadmap-moonshot.md`'s to describe (framed by `roadmap.md`).

---

## projectServer has multiple clients (which is *why* it owns the data)

The service is consumed by more than one surface, split by *how each reaches the store*: the **CLI** and a **native desktop client** (`side-quests.md`) are **direct-file clients** — they open the file-first store directly, no server needed; the **SPA** is **server-mediated** — a browser can't open local files, so projectServer is its **BFF** (backend-for-frontend), which is *why* the server exists at all. This is the forcing function for the nesting rule: **because multiple clients read the same store, no logic can live in a client** — anything one needs, all need, so behavior lives in the store's shape and the BFF, never in a client. There are **two records, divided by whether state is code-tied**: versioned/code-tied state in **git** (spine-written, the dormancy-friendly "just files" record), and free-floating state (ideas, backlog, parked handoffs) in the **off-git file-first store** (projectServer's, with a *pinned-local, never-synced* option for spoilers/legal/gifts). Multiple clients is what *keeps it honest*; the auth split is enforced server-side (for the SPA) and in the spine (for git effects), never in a client.

---

## How to launch a run (operator-facing)

This prompt is for **you, the human**, to paste at the start of a session. It deliberately makes the agent **read, then report what's ready — and stop.** It does **not** ask the agent to propose or start work; looking comes first, deciding is your next, separate message.

> You are about to run the GRAD+E loop on this project. **Before anything else:** read `overview.md`, `sdlc.md`, and `agent-guide.md` (and `tooling.md` if you'll touch the tool). Then read the project state **from disk** — the current/next groomed items, any in-flight or parked spiral, and any handoff document. **Do not act on a remembered summary.**
>
> **Then stop and report only:** what's ready to work on, what (if anything) is in flight or parked, and anything that looks blocked or mis-groomed. Do **not** propose a plan, open a spiral, or start work. Wait for my instruction.

(The agent's behavioral rules — never self-authorize, take the next groomed item, stop-and-name when blocked — live in `agent-guide.md`. This prompt just gets it to the starting line.)

---

## Honest status

*Status discipline (v0.6.11): every Built/Unbuilt names its proof-bearing run; each cut refreshes proof-bearers to the latest superseding run — a status line without a run name is an assertion.*

All four shells are specified **and have been built** in clean-room runs — and the construction arc has now been built **three times, from spec, by independent runs**: **Refract** (v0.6.7) completed the full arc; **Glow** (v0.6.8) confirmed it — additionally proving that a capability *added to the spec afterward* induced the intended build from the spec text alone, with no prior run to imitate; and **PrussianBlue** (v0.6.13) closed M1–M4 again on the current spec, self-adopting under its own spine at the M2→M3 boundary. *(This count is a status claim and goes stale — it is the census below, not this sentence, that is authoritative.)*

- **`sdlc`** — settled and runnable: the G-R-A-D loop, the four verdicts (Accept/Park/Abandon/Send-back), machine vs human gates with the policy presets, numbering, `grade blocked`, resume-onto-moved-base routing. Still open and *run-discovered* (needs a real domain): the size-of-a-spiral (anchor sizing), the non-Task subflow profiles, consolidation rhythm.
- **`tooling`** — built and proven across Canvas, Parallax, and Prism: the spine (typed state machine, four verdicts, numbering, gate policy), lint, the CLI/skill/command control surface, `grade serve`. Machine gates are **structurally** inviolable (no override path); `CloseMilestone` refuses an agent actor unconditionally. **Caveat:** human-gate authorization is *present-developer-trusted* (auth stubbed) — unforgeable enforcement is the deferred hard-trust Hardening — the cryptographic gate-token (`tooling §2`; register: `side-quests.md`).
- **`projectServer`** — built as the **`grade serve` lite tier** (Parallax, Prism): read-only portfolio view, a **structural** persona boundary (the agent surface has *no* gate-fire route — a 404, not a runtime check), control routing to the spine, and the off-git store **floor**. The heavy standing-service tier and the queryable-store uplift are later.
- **`runner`** — built to a **walking skeleton** (Prism M4; superseding proof-bearer: **Alpenglow M4**, including the pending-gate queue human-cleared from the portal): `grade blocked`, block/resume (against a labeled container fake), selection + a queryable store, the serial frontier-drain walk, resume-onto-moved-base routing, the teardown gate. Real `docker` orchestration is fenced as the deferred membrane (needs a real host).
- **`brownfield`** — principle settled (declared absence, intent-on-contact); the adoption flow is specified but unexercised (every run so far was greenfield).
- **Runs:** Indigo, Cairn, Slate, Canvas, Parallax, **Prism (v0.6.0 — the reference run: the full arc, 14 spirals, 148 tests)**, **Lumina (v0.6.2 — the public-subset reproducibility test)**, **Alpenglow (v0.6.5 — the twin: full arc self-adopted under its own spine)**, **Cicada (ad-hoc, chat-space — the knowledge-export contract)**, **Shimmer (v0.6.6 — the run whose failure forced the v0.6.7 actor-check correction; see `tooling` §2 and `projectServer` §2)**, **Refract (v0.6.7 — the first complete construction arc)**, **Glow (v0.6.8 — the confirming second sample: 24 spirals, 118 tests, resumed mid-arc)**, **Reflect (v0.6.8 — operated *on Glow's built tooling*, not a clean-room)**, **Searchlight (v0.6.8–9 — the M4.5 pre-run)**, **Rearview (v0.6.9–10 — completed M0→M4 and was judged a **failed** run: it built the tools and did not run under them, captured nothing to the store across four milestones, fired human gates through the bare CLI leg instead of the command surface, and never restarted to adopt what it had built. Its yield is the autopsy, and the autopsy is the flow-management layer — `../enhance/flow.md`)**, **Aurora (v0.6.11.1 — *retired on spec change*, mid-M2: its spine spiral hard-refused the agent at Determine, which was correct — and thereby made the `deferred` machinery **unreachable**, since nothing could then advance past the seam. That contradiction forced v0.6.13's whole escalation flow (`take`/`propose`/`decide`). Retired rather than patched, because a run half-built against changed gate semantics proves neither version)**, **LaserShow (v0.6.12 — *retired on spec change*, mid-M2, for the same reason. Its yield: the **derived-manifest mechanism worked on first contact** — it read M1's exit set from the authoritative enumeration rather than the restatement, unprompted, which was v0.6.12's primary goal validated live — and it found the skills-location contradiction (`§2` said `.claude/`, the gitignore ruling would have left them untracked))**, **Infrared (v0.6.13 — abandoned at the M1 boot and superseded; its yield is the finding that an agent reads an operator's answers to its own blocking questions as clearance, so a kickoff must say *wait for the explicit go*)**, **PrussianBlue (v0.6.13 — the fullest run to date: **M1–M4 all closed**, 21 spirals, 257 tests, and the run that **ended the bootstrap exception properly** by self-adopting at the M2→M3 boundary (`grade init` with seed counters computed from its own git log). Its findings are the bulk of v0.6.14: the layout table as an unread second document of record (three defects lived only there), `take` built at M2 with no producer until M3, the done-flag and self-throttle couplings in the drain walk, and cold-read orientation reading a stale narrative store while the spine alone stayed honest)**. *(Two runs left no written trace and were recovered only from their container archives: **Mirage (v0.6.4)** — a null run, stopped at the go-gate, built nothing; and **Alpenglow (v0.6.5)**, above, whose record is likewise an archive. A run that vanishes from the corpus is the dropped-knowledge pattern in this project's own history.)*

> **Outcomes are not all failures — the census needs three words, not two.** A run that stops early is not thereby a *failed* run, and recording it as one misreads the history. **Failed** means the run did the work badly and the yield is an autopsy (Rearview: built the tools, never ran under them, captured nothing). **Null** means it built nothing and stopped at a gate (Mirage). **Retired on spec change** means the run was **deliberately ended because the spec moved underneath it** — the work was sound, and continuing would have produced a build half-against-old-semantics and half-against-new, which proves neither (Aurora, LaserShow). The third is a **success mode of this method, not a defect**: a run that surfaces a contradiction the spec has to resolve has done exactly what a proof run is for, and retiring it is the honest response rather than patching a moving target. Distinguishing them matters because the yield differs — an autopsy tells you what conduct to prevent; a retirement tells you what the spec had wrong.

The honest headline: **the method is built, and proven buildable — on autopilot, with a provable red→green trail per spiral — including from the published subset alone.** Buildable is not the same as *builds the right tool*: a public-subset run exposed operating-envelope gaps in how a faithful build operates; the v0.6.4/0.6.5 edits closed them, and a twin run on the bare spec confirmed the closures held (proof-bearer: Alpenglow). What remains open shares one forcing function — a **real external domain** (the deferred-because-self-build cluster: anchor-forming in a real domain, the real-container membrane, external contribution, the non-Task profiles). That's M5, and why M5 must be a real project, not another self-build.

---

## Mostly owned now

What used to be orphaned mostly has homes:

- **The dev environment / workspace scaffold** — owned by **two provisioners**, split by era: **`New-Workspace.ps1`** for the bootstrap case (no tool exists yet — one source, the agent builds `grade` from spec; the three mounts `source:ro` / `out` / `remotehome`, the seed rule, the permissions allowlist), and **`New-GradeWorkspace.ps1`** for the operating case (the tool exists — a manifest composing the method payload, the tool source, and N work repos). See `launch/RUNNING.md`.
- **The bootstrap *seed* / given inputs** — `docs/` is the read-only **payload**; `vision.md` + `stack.md` are the two **given inputs** a run receives (their fill-in shapes are in `emerge/templates.md`); the agent materializes the rest from the payload.
- **The methodology ↔ implementation version mapping** — the **version model** (`roadmap.md`): `0.6.x` = construction-arc runs, `0.7` = the moonshot begins, and the harvest (consolidating a canonical `src/`) is **event-triggered, not a version step**. See `roadmap.md` for the authoritative model.
- **The git model** — owned by `tooling` (§4.3/§6): gitflow, spiral-as-feature, one durable repo, findings off-git.

Still genuinely open (run-discovered, needs a real domain): **anchor-forming in a real domain** — the size-of-a-spiral question, and its ripple into how `tooling` enforces exit criteria.

---

## How to read the set

- New here → this, then `sdlc.md`.
- Running the method by hand → `sdlc.md`.
- Building or driving the agent → this, `sdlc.md`, `agent-guide.md` (and `tooling.md` when touching the tool).
- The portfolio surface → all four shells (`sdlc`/`tooling`/`projectServer`/`runner`).

**Reading by milestone — the construction arc.** The component docs are already milestone-scoped; nothing said so, and runs were reading the whole set at every boot. Read what your milestone needs and leave the rest until you reach it. Nothing is hidden — it is sequenced.

| Milestone | Read | Not yet |
|---|---|---|
| **M1** | `../docs/sdlc`, `../docs/agent-guide`, `roadmap`, **`tooling` §7** (the operating-layer enumeration) | `projectServer`, `runner`, the rest of `tooling` |
| **M2** | above + **`tooling`** (full — spine, gates, control surface) | `projectServer`, `runner` |
| **M3** | above + **`projectServer`** | `runner` |
| **M4** | above + **`runner`** | — |
| **M4.5** | above + `../enhance/roadmap-moonshot`, `../enhance/flow` | — |

`templates` is milestone-agnostic — consult it when you need a starting shape, never as a read-set obligation. `side-quests` is a **register**, not a read: consult it when something you are about to build may already be deferred there. `../docs/commentary` is the operator's, never a run's.

**Why this is not merely convenience.** A milestone's read-set is part of what "at this milestone's earned clarity" means. Reading `runner` at M1 does not make M1 better — it invites building against a surface three milestones away, which is the diagonal's own failure mode arriving through the reading list.
