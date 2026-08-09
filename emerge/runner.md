# GRAD+E — Runner

**Version:** 0.6.16 · the outer layer — orchestration of agents and containers across projects

> **Status — whose?** *A prior run's, not yours.* This banner records what **one clean-room run** reached; it is **not a claim about the repo you are reading it in.** Check your own `state.json` and `src/` before treating any of it as already-built — a later run found this document claiming a built runner while its own tree had no `Grade.Runner` project at all, and had to catch the banner to avoid trusting it. **Read status lines as another run's history; read the rest of this document as your spec.**
>
> **That run: BUILT to a walking skeleton in M4.** This document was the M4 build target, written normative-but-provisional — and that run built it: **block/resume, dumb-client/smart-query selection, the serial frontier-drain walk, resume-time staleness routing, and the claim/teardown gate all executed and passed** (against a labeled *container abstraction* — a fake, not real Docker). The one part still unexecuted is the **real-`docker` membrane**: live container orchestration needs a real host (the proof ceiling, codified into M4). The spots that were marked **⚠ provisional** were validated or corrected by the run rather than cargo-culted. The genuinely-open forks (the store's exact queryable shape — resolved far enough to build; the contribution-to-a-living-system reconcile — still open, needs a real upstream) were validated or left explicitly open by the run.

---

## 0. What this is

The **runner** is the orchestration layer that stands up and tears down the container a spiral runs *inside*. It is **outside the agent** — agents are ephemeral, per-session, and mortal; the runner manages them, and is the **first genuinely persistent component** in the system. It manages work **across projects and repos**: marshal code in, spin an isolated container, run a spiral (or drain a set), claim what's useful, tear down.

**The defining boundary: a spiral is unaware of the runner.** From inside the container — where `sdlc` and `tooling` live — there is no runner. The spiral opens, runs G-R-A-D, hits a verdict or signals `blocked`, and stops. It does not know a runner marshalled it in or will tear it down. The runner is the thing that *contains* the spiral's world, not a part of it. The only seam the inner ever sees is described in §8.

This places the runner **past `projectServer` on the nesting** — it adds *reach* (unattended, cross-container operation), never correctness, and like every outer shell, removing it leaves every inner layer fully working (you run spirals by hand in a container, as early runs did — the human *was* the runner). It **consumes** `projectServer`'s surfaces (the `/human` gate-fire, the off-git store, the pool); it does not wrap or replace them.

---

## 1. The membrane

The runner is, at its core, a **boundary-crossing membrane** between the stable, distributed outside (authoritative repos, the durable store) and the disposable, container-scoped inside (where a spiral runs). It has three rules:

- **Inbound is a projection.** Everything entering the container is a **read-only checkout of authoritative outside-state** — the repo at a known commit, the spec docs, the slice of the pool this spiral needs. Nothing inside the container is authoritative; it is all a working copy of something that lives outside. (This is the method's "usable away, usable dormant" posture made physical.)
- **Outbound is two explicit channels plus default discard.** Code that earned a verdict leaves through **git** (the `tooling §4.3` routed/spine-driven path — the container has no interactive human shell, exactly the asymmetry that path exists for). Findings, decisions, footprints leave through the **off-git store**. *Everything else is discarded with the teardown, on purpose* — "claim what's useful" is an explicit, enumerated act, never a hope.
- **Teardown is gated on a confirmed claim.** The container cannot be destroyed until the runner has **verified** that what the verdict said to keep is durably outside it. This is the runner's one inviolable rule, the analog of the spine's "no operation reports red as green": **no teardown reports a loss as kept.**

---

## 2. The provisioning primitive (the inbound half — built)

The inbound half already exists as a provisioning script (`New-Workspace.ps1`, developed separately; treat its own help as authoritative for current flags). It establishes the container topology the membrane needs:

- **Three host-mounted channels for code, work, and agent state.** `source` → `/source:ro` (the authoritative outside-state, **read-only** — the agent *cannot* corrupt it; an entrypoint copies it to a working tree). `out` → the working copy, a **live host mount** (so the working tree is already outside the container the whole time — a crash loses nothing on disk; the incremental-harvest problem solves itself). `remotehome` → `/home/dev`, the **agent's own persistent state** (its auth, config, session detritus) — a third channel, distinct from code and findings, that survives container restarts.
- **A dedicated knowledge mount is *not* a required channel — the working copy already satisfies the contract.** `tooling §2` requires the knowledge store on "a persisted path by contract," and the argument for a separate volume was that a container-local path cannot satisfy it. **But the working-copy mount is host-side and persisted, and the store lives inside it** — so the contract is met by a channel that already exists. A dedicated volume adds nothing to *survival*, and nothing to *availability* either: clones of one run share the run directory, so knowledge a clone drains is already visible to the next clone through the same mount. **And a mount was never what made knowledge move.** Plain persistence is not orchestration — a mount makes knowledge *survive* teardown; it does not make it *travel*. Draining a session's learnings at teardown and loading them at spawn is the runner's active work, over whatever path the store is on. **The one thing a dedicated volume would buy** is knowledge outliving *the run directory's own deletion* — a cross-project concern, and cross-project knowledge is the standing serve's job (`../enhance/roadmap-moonshot.md`, M6), not a filesystem's. So specifying it now is a channel built for a consumer scheduled elsewhere: **speculative generality, in the provisioner.** *(A run reading the older text correctly expected a mount the provisioner never attached, checked, and reasoned its way past it. The doc was ahead of the container, and the doc was wrong to be.)*
- **A fourth channel: the installed tool — the one that is genuinely missing.** A spawned clone must come up with `grade` **installed and on `PATH`**, **built from the payload it was provisioned with** — not left to discover, pack, and install the tool before it can use it, and not fetched from anywhere else. Installing from the payload is the anemic-correct form and it does more than save a mount: the installed tool is then, *by construction*, the one this run's spec describes — so the stale-install problem is **eliminated rather than mitigated**, because there is no separate artifact that can go stale. *(A shared package source — a folder of packages, later a feed — is a later notch, warranted only when something outside a run consumes the tool. Building one now is a channel for a consumer that does not exist.)* Verified at the bridge's featureset-readiness gate (`../enhance/roadmap-moonshot.md`, M4.5). This is the **only** channel specified and absent from the script; a run found the tool reaching `PATH` only because an unrelated spiral installed it by hand, and was bitten twice by an install that was present but stale.
- **The method layer is baked into the base image** — language toolchains, the agent CLI, environment fixes, and (once packaged) `grade` itself — so a container is **method-ready at birth.**
- **The spec set rides in as part of `source`** — it is a host-side prep step (drop the docs into the project folder before provisioning), not a fourth mount.

What the script does *not* yet have is the runner's **head**: the loop, the claim step, the pool-pull, the gated teardown. Those are §§3–6, and they are M4's work.

---

## 3. Block and resume

A spiral signals its own halt with **`grade blocked`** — an *inner* spine verb (the spiral calls it; see `sdlc`). The runner's job is the **reaction**, which is *outer* and invisible to the spiral:

- On `blocked`: the runner **pauses the container** (stop, do **not** tear down — the live mounts mean a stopped container loses nothing) and **squashes the agent.** A blocked spiral has **no running agent and therefore holds no credential.**
- On unblock (the blocking condition clears — verdict fired, dependency landed, human answered): the runner **rehydrates** — restart the container and **summon a *fresh* agent** that reconstructs context from the spine ledger and on-disk artifacts. This works *because* the method keeps state in the spine and artifacts, never in the agent: the agent was always designed replaceable mid-spiral.

**Two properties fall out, and they are the reason for the squash-and-respawn design:**
- **Resume is always a cold start.** There is no warm agent to resume; every rehydration reconstructs from preserved state. The cost (context reconstruction) is one already paid on any cross-session resume.
- **Blocked work survives credential change.** Because a blocked spiral holds no credential, **key rotation or token expiry cannot break it** — the current credential is re-supplied to the *fresh* container at rehydration. Don't try to keep a credential alive across a block; kill the holder, re-supply on resume.

⚠ **provisional:** the exact pause/teardown timing and the rehydration payload's *completeness* (can a stone-cold agent resume a mid-Act spiral from the ledger alone?) are designed, not proven. M4 validates them.

---

## 4. Selection — dumb client, smart query

The runner's selection client is **trivial: `pick(readyList)`, take the first.** All judgment lives in the **query** that produces the list — which the store/`projectServer` computes, because it sees the whole graph. This satisfies the spine's *no-agent-fired-opens* invariant: the **human owns the ranking policy** (authorized once), the runner merely executes a selection the policy already made.

A policy is a query over the pool's dependency graph — **the graph itself is authored by Groom** (`sdlc §1`: the `blocked-by` edges are a Groom output; the runner walks a frontier Groom drew), e.g.: **filter** = only surface nodes with ≥1 ready downstream (n+1 as a *liveness guard* — never do work that dead-ends; this is also why n+1 is *advisory, never binding* — it shapes surfacing, never authorizes the next node); **sort** = lowest priority+severity; **tiebreak** = how many nodes this unblocks (critical-path-ish, computable from the DAG). Because the policy is *just a query*, **selection strategy is a swappable, human-authored artifact**, not runner code.

**Degradation:** the rich query wants the store's *queryable-graph* tier (it can rank by transitive blocking-count). On the **store floor** (the flat local off-git store that ships with `grade serve`), the runner degrades gracefully to "`ready` = blocked-by satisfied, pick any" — still correct, just unranked. The runner therefore does **not** block on the store's rich tier; it is the store's *driving consumer*, and M4 hardens the store toward what the query needs (see §10).

---

## 5. The walk

- **"Drain until blocked" (the buildable floor).** The runner drains the **ready frontier** in ranked order — and the frontier *grows* as spirals complete (each Accept can unblock new nodes) — until nothing is ready (everything left is blocked). Serial, one container at a time. This is a free upgrade over pick-one-and-re-query.
- **"Fan out to remaining unblocked items" (a deferred uplift, ⚠ provisional).** Spinning a *second* container is a **phase change into concurrency**, which collides with three serial assumptions: **git** (concurrent claims can conflict — turning self-contained outbound into the moving-target problem internally), the **global spiral index** (becomes a contended resource needing atomic allocation — the existing `AtomicFile`/`FileLock` machinery becomes load-bearing for a new reason), and **undeclared conflicts** (two spirals with no `blocked-by` edge that still touch the same files). Concurrency buys **only wall-clock parallelism**, nothing in correctness or completeness — the serial drain reaches the same end state. Its hazards are **invisible until you have two containers**, so building it before they hurt would encode unobserved guesses. → Serial drain is the floor; concurrency is a later tier implementing the same drain-the-frontier contract with parallelism behind it.

---

## 6. Resume-time base-staleness routing

A paused spiral is **not** concurrent — but its **base can go stale while it waits**: another spiral may Accept and move `development`. The reconciliation lives in the **resume transition**, computed from git, not stored on the block:

- **Base unchanged** (HEAD is where this spiral branched) → **plain resume.**
- **Base moved, branch merges clean** (orthogonal work) → **merge.** Abandon would waste valid work.
- **Base moved, merge is dirty** → **abandon and re-groom fresh** against current `development`, carrying the captured learnings forward.
- **Never rebase.** Rebasing rewrites the spiral's commit history and **launders the f2p red-before-green audit trail** — the provable-from-git property that is the method's advance over self-reported ordering.

Abandon-fresh is the **safe default** *because `grade blocked` already externalized the learnings* to the store: abandoning loses the stale branch, not the findings, and the fresh spiral is a low-discovery re-run informed by the banked high-discovery pass. **Parallel work is the normal texture of portfolio work** — base-moved-under-a-blocked-spiral is not an edge case — so the runner needs this routing from the start. It is serial and git-computable; no concurrency machinery required.

---

## 7. The flows — two axes

- **Inbound, by what's in `source` at start:** **greenfield** (blank + docs → first spiral is Step-0 bootstrap), **add-to-project** (a real repo + docs → first spiral is brownfield adoption; `grade init` idempotent, never-clobber — see `brownfield`), **install** (the image build — orthogonal; its real job is placing the method layer so the other two can read it).
- **Outbound, by where output lands:** **self-contained** (back to its own repo — the case the membrane handles cleanly) vs **contribution-to-a-living-system** (e.g. `add-to-projectServer`, or contributing into an actively-developed external app (`roadmap` — the ecosystem case) — the target **moved while the spiral ran**, so claiming is *reconcile/rebase-onto-living-upstream*, not just merge). The second mode **breaks the clean "inbound is a projection of authoritative outside-state" property** (the projection is stale by claim time) and is genuinely new.

⚠ **open (not resolved here):** the contribution-to-a-living-system reconcile mechanism. The ecosystem contribution mode (`../enhance/roadmap-moonshot.md` — the first real feature, FP-001) forces it the moment that work is real. The internal version of the same problem is what concurrency (§5) re-creates.

---

## 8. The seam to the inner

Everything the inner layers (`sdlc`, `tooling`) need to know about the runner is this: **a spiral runs inside a container managed by an outer runner, and is otherwise unaware of it.** The only inner-visible verb is **`grade blocked`** (the spiral signals; the runner reacts — §3). The only inner-visible consequence is that a spiral **may be resumed onto a moved base** (§6), which the inner expresses as resume routing. The inner spec does **not** describe how the runner works, because the spiral never needs to know — and keeping it that way is what lets the runner be split, replaced, or run-by-hand without touching the lifecycle.

---

## 9. Provisional and open — read before building

- **⚠ provisional (designed from argument; M4 may correct):** pause/teardown timing (§3); rehydration-payload completeness (§3); the claim/verify-before-teardown mechanism (§1); the concurrent walk (§5).
- **Open (M4 resolves against evidence):** the off-git store's exact *queryable-graph* shape; the contribution-to-a-living-system reconcile (§7).
- **Settled enough to build to:** the membrane's three rules (§1); the three-channel topology (§2); block→pause→squash→cold-respawn (§3); dumb-client/smart-query selection with graceful floor degradation (§4); serial frontier-drain (§5); resume-time staleness routing with never-rebase (§6); the flows taxonomy's inbound axis (§7); the inner seam (§8).

---

## 10. Placement — M4, as the store's driving consumer

The runner is built in **M4 (operationalization)**, *together with* the store-hardening, as **one walking skeleton** — thinnest runner walking the thinnest store, pulled by one real spiral end-to-end, then fleshed together. The coupling is the reason: the store-hardening must be built *to what the runner's selection query reads*, or it builds query-richness against a guessed schema (the hollow-artifact failure). The runner is **what the store-hardening is for.**

M4 is the **intended dense-interconnection center** of the construction arc — the runner lands into a web the prior milestones built (spine, portal, store, contract), and integrates with all of it. That concentration is **by design**: pre-v1.0, milestones grow superlinearly because the system is *constructing its own connections*; the walking skeleton is the method for *discovering* that possibility-space rather than enumerating it. (This superlinear property is **bootstrap/pre-v1.0 only** — after v1.0 the shells exist and interconnection-load tracks the actual work, which is sparse, not a cartesian join.)

---

## Relationship to the rest of the set

`sdlc` owns the inner seam (`grade blocked`, resume routing). `tooling` owns the per-project spine the runner drives a container around. `projectServer` owns the surfaces the runner consumes (the `/human` gate-fire, the off-git store, the pool). This document owns the **orchestration above all of them** — and like `projectServer`, removing it leaves every project still fully workable by hand.
