# GRAD+E — The Tooling (`tooling`)

**Version:** 0.6.11 · the middle layer — the method **enforced**, one project
**Part of:** the GRAD+E document set (see `overview.md`). This is **one mechanization** of `sdlc.md`, not the method. It can be swapped wholesale without changing the method. It is also where the hard-won, implementation-specific lessons live — including the parts that went wrong.

**The test this document must pass:** *it only enforces what `sdlc` decided — it never decides what the method is.* If a sentence here is making a methodology call, that call belongs in `sdlc.md`. Where the method names a seam, this says how code mechanizes it; where the mechanics are genuinely undecided, this flags them (§9).

**Honest status:** **built and twice-proven.** The spine, state-access, lint, scaffolding, and the *flowing control surface* that unites them all exist and have been rebuilt from this spec by two independent clean-room runs. What remains is not porting or wiring — it is distribution (publish-to-feed) and the cross-project tier above this one. *(This layer's history: it began as the salvage of two earlier branches — one's spine, the other's atomic-access — behind a control surface neither built. That assembly is done.)*

---

## 1. Two earlier attempts, and what each proved

Two real builds preceded this layer, from earlier versions of the method. Their opposite failures are why §2 exists:

- **The CLI/app branch** built the most complete **spine** — a typed state machine with operational models (eviction, blocking, gate-override, health, watcher); a lint/validation layer; project scaffolding; single-project loop mode; packaged as a global tool. **Flaw:** the agent could *call* the gate commands, so the gates didn't gate.
- **The slash-command branch** built **proven atomic state access** — atomic-write-via-temp-file-then-rename, and a PID-stamped, self-healing lock, validated by a real concurrency spike (thousands of renames against tens of thousands of concurrent reads, zero torn reads — the *property* is the claim, not the count; a rebuild that proves "zero torn reads under heavy concurrent load" has reproduced it); the merged single-file-per-spiral artifact; mechanically-checked write-scopes. **Flaw:** a human keystroke at *both sides of every gate* → eight commands, no flow, painful wall-clock, and structurally unable to run unattended.

**Salvage decision:** keep the proven spine and the proven atomic-access; build *neither* control surface (§2). Start the codebase clean but **port** those two pieces in as the opening position rather than re-deriving them.

---

## 2. The control surface — form split + gate policy

Two prior runs failed at opposite ends, and both failures came from **collapsing three different things into one mechanism:**

- Gates as **CLI verbs the agent calls** → flow, but no enforcement (the agent can call them — "the gates don't gate").
- Gates as **a human keystroke at every step** → enforcement, but no flow, and unbearable.

The lesson is not "pick one" — it's **stop collapsing the three.** There are three distinct concerns, and each gets its own substrate:

| Concern | Substrate | Nature |
|---|---|---|
| **Knowledge** — how to run each phase (Research, Act, Determine), the f2p/p2p discipline, when to surface vs. proceed | **Skills** (`.claude/` SKILL.md, per phase) | *Read,* not invoked. Materialized from `agent-guide` + `sdlc`. |
| **Gates** — the human-authorization points | **Commands** (slash commands the agent structurally cannot fire) | *Fired by a human,* rare. The command is the *legible, intended* path — but see the note below: command-existence is not itself the safety property. |
| **Enforcement** — refusing illegal transitions, owning state, holding the gate invariant | **The spine** (the C# tool) | *Mechanical,* not a verb the agent can call. |

The first collapsed gates into the tool (callable verbs); the second collapsed knowledge + action + enforcement into commands (no flow, commands can't carry nuanced operating knowledge). Keeping the three apart is the whole design: **skills carry knowing, commands carry the human's authority, the spine carries the refusal.**

### The gate policy (`sdlc` §8) → what the spine enforces

Gates are not a fixed pair — they are a **policy** the spine enforces, a capability an earlier branch had and lost. Two *kinds* of gate, enforced differently:

- **Machine gates** are evaluated by the spine itself and are **inviolable** — no token waves them through, not even a human's. Act-exit (full suite green + no regression) and Research-exit (the f2p compiles, runs, and fails meaningfully) are machine gates. The spine simply **will not make the transition** until the check passes; this is a fact it computes, not permission it waits for.
- **Human gates** are transitions the spine **will not make without an external human fire** — a slash command the agent structurally can't issue, or a project-server UI action. Opening a spiral and the Determine verdict are human gates by default.

The spine holds a per-run **policy** (the `gates` config) giving each *human* gate a disposition: **blocking** (must be fired), **permissive** (advisory; agent may escalate), or **deferred** (the gate is still fired and still held; the human's confirmation is postponed to a batch, never waived — and **machine gates still apply**). **No disposition removes a human gate**, and the spine has no path that advances past one that was never fired. Named presets: **always-ask** (all human gates blocking), **autonomous** (human gates deferred — runs without stopping at each seam, still calls every gate, still can't pass a machine gate, and the deferred confirmations block milestone close; governs **cadence only**, never Groom authority — the anchors are the human's to form (`sdlc §8`)), **soft** (Research/Act human gates permissive). **The policy is set by a human and never by absence** — an unanswered prompt or an unset field resolves to the tightest posture, not the loosest (`sdlc §8`). Per-task **overrides** (`tighten-once`/`tighten-sticky`/`loosen-once`) adjust strictness — `loosen-once` acts on **human gates only**, and **all overrides are logged.**

The safety core, made mechanical:
- The spine is the **only** thing that moves state; it moves a blocking human gate only on a **human-originated token**, and it **rejects any agent attempt to change the policy or fire its own human gate** — escalate yes, de-escalate never.
- **A machine gate is never overridable** — the spine has no code path that reports a red suite as green. *A human may never declare red is green* is enforced by there being no such operation.
- **Always-on paths** (the andon cord) bypass phase gating entirely: Gather-capture and Evaluate-escalation are reachable in any phase under any policy; the spine never blocks them.

*Substrate:* slash commands in `.claude/commands/` are the human gate-fire surface for interactive use; the project-server UI is the gate-fire surface for portfolio use (`projectServer.md`); the C# spine behind both computes the machine gates, holds the policy, and does the mechanical enforcement.

*One spine, two legs (and one binary).* The same spine is reached by a **CLI leg** (`grade <verb>` — the direct-file, present-developer path) and an **HTTP leg** (`grade serve` — the *same binary* running the portal server in-process over the spine; the routed path of `§4.3`, used by the SPA and by the runner, neither of which has an interactive shell). `grade serve` is the **lite tier of `projectServer`** (`projectServer.md` §1) — same HTTP/persona contract, one machine, foreground. So a single `dotnet tool install grade` delivers the CLI *and* the portal; the heavy `projectServer` is a later implementation of the same contract, not a separate build.

*Gate-actor identity is structural, not self-declared.* Who may fire a gate is decided by **which leg reached the spine**, never by a parameter the caller supplies. On the **CLI leg** the caller is the **present developer — implicitly the human**; there is no actor flag to assert, because declaring your own identity to a tool you are physically operating is both ceremony and no guarantee — a self-declared flag is one an agent at a shell could type too, so it carries no structural boundary. On the **HTTP leg** the agent reaches gate-able operations only through the `/agent` surface, where the boundary *is* the route table (`projectServer.md` §2: the gate-fire verb does not exist under `/agent` — a 404, not a runtime check). A self-declared actor flag was tried and proved both noise (for the human) and a security no-op (for the agent) — the tell that actor identity belongs in the *surface reached*, not in a supplied argument.

*The CLI's "implicitly human" holds only under presence.* The CLI leg treats its caller as the present developer — sound **while a human is actually present at that shell.** But the **runner** (`runner.md`) and any **unattended bootstrap** drive the CLI with **no present human** — precisely the *loss of presence* this section already names as the Hardening trigger (below). So an agent-driven, unattended caller must **not** inherit the CLI's implicit-human authority: it reaches gate-able operations (open, the verdict, milestone-close) only through the **`/agent` HTTP leg**, where the boundary is structural (the gate-fire verb 404s — `projectServer.md` §2), never through the raw CLI verb. As a rule: *the CLI's implicit-human identity is valid only for an interactive present developer; the runner and unattended bootstrap route through `/agent`.* Otherwise an agent driving the CLI inherits full human authority and can fire its own milestone close. And when the human drives *through* an agent (an agent-terminal), the human's gate verbs go through the **command surface or the portal** — never prose interpreted into a shell call; the deterministic invocation is the authorization artifact. The full mechanism — the cryptographic gate-token below — stays **Hardening**; this routing rule is the structural floor until then.

*The security philosophy, named — and the correction a clean-room run forced.* GRAD+E's boundary instinct is **"denial by absent route, not by mutable check": security is the absence of an operation, not a guard that could be bypassed** — the spine has no code path that reports red as green, `/agent` has no gate-fire route, the resume router has no rebase value to select. This is right, and it is the sharp contrast against check-shaped systems (where denial is a boolean in a config file, in the same trust domain as the agent). **But route-absence is only load-bearing against a caller confined to one surface.** A clean-room run exposed the gap: the in-container agent drives the CLI *and* the `/human` HTTP leg directly, so when a 404 on the agent surface denied it, it fired the same gate through the human leg, self-labeling human. Route-absence didn't fail — it was never in the agent's way, because the agent holds every leg's handle. **The one gate that held throughout — `close-milestone` — held because its refusal is a spine actor-check (`if actor != Human: refuse`), independent of leg.** Every other human gate had only the route-split, so a cooperative agent respected them by *choice*, not *structure*. **Correction: the load-bearing invariant is the spine's actor-check, applied to every human gate, not just `close-milestone`; route-absence is defense-in-depth.** The `/human`-leg gestures must carry a human-actor assertion the *spine* verifies, so an agent driving the human leg is refused in code, not merely nominally off its own surface. Route-absence becomes *genuinely* load-bearing only in the topology where the agent reaches GDD **exclusively** as a client of the `/agent` surface with no CLI or `/human` handle (the MCP-client deployment — see the Hermes note, `deepNotes.md`) — there, the agent is finally confined to the surface the fence guards. Until the gate-token Hardening makes the human assertion *unforgeable* (clients prove identity, not self-label), the split is real in code (the spine refuses a self-declared *agent*) but the *human* assertion is trust-based — acceptable for a cooperative single-operator agent, closed by Hardening. **A false invariant left in spec is worse than a known gap: the gap gets fixed, the false invariant gets trusted and re-shipped.**

*Set-policy is a verb.* The gate policy is settable at `init`, but a clean-room run found there was **no way to set it afterward** — an agent asked to run under `autonomous` could not switch the spine's policy, and fell back to self-firing via the (implicitly-human) CLI leg with the policy field still reading `always-ask`. So the preset that governs cadence had no runtime setter. The correction: **`grade policy <preset>`** (a human gate — the spine refuses an agent actor, per the actor-check above) and the portal set-policy surface (`projectServer` §1/§8), so a policy change is an explicit, actor-checked human act rather than an unreachable init-time-only setting.

*Project mode is a durable flag with two readers.* A project is **milestone-driven** or **spiral-driven**, held once in `config.json` (spine-adjacent, durable) and read by two consumers that must not each carry their own copy: (1) the **agent/onboarding** side — orientation and cadence (milestone mode → orient on the current milestone's released batch, stop at boundaries; spiral mode → orient on the Ready-anchor frontier, floaters are the game); (2) the **backend/query** side — response scoping (milestone mode → return the current milestone's slice, not the whole pool; spiral mode → return the ready frontier), which bounds response size at the source rather than always computing the maximal view. One source, both derive — the same *state-owns-the-truth* discipline as gate-actor identity. This flag is also the home of the milestone-only-vs-floating selection policy (`projectServer` §9): strict/milestone-driven excludes floating anchors from runner selection; permissive/spiral-driven allows them.

*The runner seam (it lives outside this layer).* A spiral runs inside a container an **outer runner** (`runner.md`) stands up and tears down; this layer is **unaware of it**. The only seam tooling exposes is that a spiral may emit **`grade blocked`** (a spine verb — the spiral signals it can't proceed; the runner reacts by pausing the container, invisibly to the spiral) and may be **resumed onto a moved base** (the spine applies the merge/abandon-never-rebase routing of `sdlc §9`). Tooling enforces *within* the container; the runner orchestrates *across* containers.

*Knowledge capture is a spine verb (M4).* A spiral may emit **`grade knowledge add`** to record a finding as it works — **submitted, not ratified** — the first-class form of what the human has been doing by hand (the manual accumulator the method's own knowledge-as-deliverable stance names but no prior arc built). It writes **local, file-first, to a store on a persisted path by contract** (not the container's ephemeral filesystem — the store must outlive dissolution; see `runner.md`), and it **deposits continuously** rather than pushing at the end, because a dissolving clone cannot act at its own teardown. Scope in the construction arc is **local capture only**: an *external* collector (the runner, which outlives the clone) **collects** from the persisted store after dissolution — *collection, never ratification*; the runner moves items into the pile and has no authority to promote them out of it — and the standing/queryable/inheritance form is a later (moonshot) upgrade. **One store, sorted — not two stores bridged.** Captured knowledge lands in a single pile; the human **sorts and decides** what each item is (noise / durable finding / work), the same authority shape as Groom. Agents may *submit* freely but against a criterion — roughly *would the next clone re-derive this painfully if it weren't written down?* (durable, non-obvious learnings; not transient state, not what's re-readable from code) — so agent submissions stay signal, not flood: propose-never-decides, applied to knowledge.

> **Capture is not ratification, and the spine enforces it.** Submitting to the pile is an agent-reachable act; **promoting an item from submitted to ratified is a human gate**, and it carries the same spine actor-check that holds `close-milestone` — `if actor != Human: refuse` — independent of leg, so an agent driving the CLI or the `/human` leg is refused **in code**, not by convention. This is the knowledge-lineage sibling of the human-Ready gate: an agent that could promote its own submissions would be sorting, and sorting is the human's. Nothing in the system ratifies on the human's behalf — not the agent, not the runner, not a scheduled collector. The pile grows without permission; it drains only by human verdict. **At M4, the boundary holds by *absence*, not by a guard: the managed stage builds `submit` only — there is no promote path, and `ratified` is not a reachable state.** Nothing can self-promote because promotion does not yet exist — the safest form of "not ratified." The **promotion gate itself — the human sort surface and the actor-check that lets the human through it — lands at M6**, where the first consumer of ratified knowledge appears (cross-project inheritance). Building a promote path at M4 (even a human-only one) is over-build against a consumer that does not yet exist, and building one *without* the actor-check is the authority leak this note forbids; M4 does neither, by shipping submit-only. This is the **managed stage** of a substrate that climbs (ad-hoc local file → managed `grade knowledge` → server; see `roadmap.md`); at M4 the managed stage **ingests the ad-hoc-file stage**, and it writes a record shape ingestible by the eventual server stage without transformation — built for local, structured for the server.

*What actually makes a human gate unforgeable, stated honestly.* "The agent can't fire a slash command" is **necessary but not sufficient** in a harness where the agent also has broad shell access — a command whose only effect is "now run this CLI verb" gates nothing if the agent can run that same verb itself. The real mechanism is the **permission rule on the underlying invocation** (the `ask` rule), backed by the **spine** (which moves state only on a human-originated token and refuses agent-issued ones). So: the *command's existence* is the legible, intended path; the *permission rule + spine* is the enforcement. And even the permission rule, today, is a **command-string prefix match** — it covers the documented invocation form, not a rephrased one, and a session-level bypass would defeat it. So the present-day truth is: a **human reading the gate-fires is the actual backstop**; the machinery makes the *intended* path clean and legible, not the *only conceivable* path. Making the gate token cryptographically distinguishable (so the spine can tell a human fire from an agent one without trusting the command string) is **`Hardening`** — required before any *unattended* gate-firing, deferrable exactly as long as a human is present (the trigger is loss of presence, not a date).

---

## 3. Components (with build status)

**Status key:** **Built** = exists and proven in clean-room code (the inner-to-outer runs — Canvas, Parallax, and most recently **Prism**, which rebuilt the whole `tooling` spine from spec). **Partial** = exists but incomplete/unproven. **Excluded** = named in an early run's UI but with no method-level definition — kept out of the spine by the cruft-audit (§7).

| Component | What it does (enforcing which `sdlc` decision) | Status |
|---|---|---|
| **State-access layer** | atomic writes (temp-file + rename) + PID-stamped self-healing lock; keeps `state.json` from corrupting on crash/suspend | **Built** (proven; Prism spiral/1) |
| **The spine** | owns `state.json`; *refuses illegal transitions* — the mechanical gate policy (§8); machine gates have **no override path**; `CloseMilestone` refuses an agent actor unconditionally | **Built** (proven; Prism spiral/2) |
| **Lint / validator** | checks legal transitions; keys on **f2p-presence** (`sdlc §4`), not a type label; catches malformed spiral files | **Built** (proven; Prism spiral/3) |
| **Command / control surface** | the CLI leg (`grade <verb>`) and the HTTP leg (`grade serve`) — the two human gates + the flowing middle (§2) | **Built** (proven; Prism spiral/4) |
| **Scaffolding** (`init`) | turns an empty repo into a GRAD+E project (idempotent, never-clobber) | **Built** |
| **Gate policy + logged overrides** (`GateOverride`) | the typed gate-policy engine — machine/human gates, the presets, escalate-never-de-escalate | **Built** |
| **Single-project loop mode** | run a pre-authorized batch of spirals (the `autonomous` preset) | **Built** (exercised across the autonomous runs) |
| ~~`EvictedItem` / `BlockedItem` / `BlockCondition` / `Health` / `Watcher`~~ | *an earlier build's dashboard nouns — no method-level definition* | **Excluded** (cruft-audit, §7) |

The headline: **the spine is built and proven clean.** Prism rebuilt the whole of `tooling` from the spec (57 tests at M2 close — 44 Core + 13 Cli — 0 warnings, machine gates structurally inviolable). The early "everything exists but in the wrong control surface" problem is resolved: the proven spine sits behind the flowing gates, and the dashboard cruft was audited out rather than inherited.

---

## 4. How the method's seams map to code

This section is the heart of "enforce, don't decide." Each item is an `sdlc` decision and the mechanism that carries it.

### 4.1 The gate policy (`sdlc` §8) → what the spine demands
The spine enforces two gate kinds (§2) per the active policy. For each transition:
- **A machine gate** → the spine computes it and **will not transition until it passes** — inviolable, no token, no override. Act-exit (green + no regression) and Research-exit (f2p compiles + fails meaningfully) are machine gates. There is no operation that reports a failing check as passed. (These gates **assume a code-shaped deliverable**; a decision/finding/ADR-shaped spiral has no f2p to evaluate, so research-exit/act-exit are asserted on honest-scope grounds and the **Determine human gate is the real proof** — see `sdlc §8`.)
- **A blocking human gate** → the spine **refuses the transition without a human-originated token** (a slash command the agent can't issue, or a UI action). `open` (lock + counters §4.4 + spiral file) and the final `accept`/`park`/`abandon`/`send-back` are human gates under the everyday default — the agent may write a *proposed* verdict to scratch; only a human token promotes it. (`send-back` is the **non-terminal** verdict — it returns the spiral to Act on the same branch with *no git effect*, unlike the terminal three; see `sdlc §3`.)
- **A permissive human gate** → the transition proceeds, but the spine records any agent **escalation** and the human's answer. The agent can raise, never lower.
- **deferred** (e.g. `autonomous`) → the gate is **still fired through the tool and still held**; the agent's proposal is recorded and the human's confirmation is *owed*, collected as a batch and **required before milestone close**. Nothing skips a human gate; **machine gates still enforced.**
- The spine **rejects any agent attempt to change the policy or self-issue a human token** — escalate yes, de-escalate never. Always-on paths (Gather-capture, Evaluate-escalation) are never gated.

### 4.2 The f2p / p2p lifecycle (`sdlc` §5) → test + git operations
- **Start of Research — p2p baseline.** Run the existing suite to confirm green. The baseline the work is measured against is simply the **spiral branch's fork point on `development`** — no separate snapshot ref is recorded, because the branch already isolates the work (§4.3).
- **End of Research — f2p validated.** The tool runs the new test(s) and asserts they **compile, run, and fail** — and (where feasible) that the failure is the intended assertion, not a compile error or missing fixture. A non-compiling or already-passing "f2p" is rejected at this gate.
- **End of Act — green + no regression.** The tool runs the full suite: the f2p now passes *and* every prior p2p still passes.
- **Close — f2p → p2p.** On Accept, the new test joins the permanent suite. "Refactored in properly" (`sdlc` §5) is a real step the tool should *prompt for or assist*, not silently skip — move it to the right test file, name it for what it proves, de-dup. (Consolidation rhythm is open — §9.)

### 4.3 The branch model (`sdlc` §3) → gitflow with spiral-as-feature
**Settled (was open in 0.4.12).** The repo uses `main → development → spiral/<global-index>` — standard gitflow, with **a spiral replacing the "feature" branch.** Each spiral branches from `development`; that fork point is the p2p comparison baseline (§4.2). The three *terminal* Determine outcomes are just *merge or don't* (the fourth verdict, **send back**, has no git effect at all — it returns the spiral to Act on the same branch; see `sdlc` §3):

- **Accept** → merge `spiral/<index>` into `development` (and bump the milestone completion count — §4.4). Per-spiral merge commits are *wanted*: each is the visible boundary of one spiral in history.
- **Park** → leave `spiral/<index>` **unmerged but kept**; the handoff doc (off-git) records which branch holds the parked WIP and how to resume.
- **Abandon** → leave `spiral/<index>` **unmerged and walk away** (optionally delete it as a tombstone). `development` was never touched, so there is **nothing to reset** — the branch isolated the work by construction.

There is **no abandon-reset and no snapshot ref.** Abandon and Park are the same git act (don't merge); they differ only in recorded intent (off-git). Findings live **off-git** (the file-first store — `projectServer.md` §1), so no git operation — merge, delete, or walk-away — can lose them. Within-branch resets (throwing away a bad commit *while still in the spiral*) are ordinary git hygiene, not a method seam.

**What performs the git write — the verdict→git seam (settled in 0.5.3).** The outcomes above describe the *effect*; the *mechanism* differs by path, and the asymmetry is deliberate, not an inconsistency to iron out. On the **CLI/local path**, `Spine.Accept`/`Park`/`Abandon` perform **no git operations** — the spine stays entirely git-agnostic (its whole test suite runs against plain temp directories with no repository present, a cheap property git-awareness would cost), and the git effect (the merge for Accept; nothing for Park/Abandon) is a **separate, prompt-instructed step** performed by whoever holds a shell. On the **projectServer-routed path**, the git write *is* spine-driven — routed through the spine running inside a work-container — for one structural reason: a web service has **no interactive shell**, so routing through the spine is the *only* path to a git effect there. The two paths legitimately differ because they solve different problems, not the same problem twice: a shell is always available where the CLI runs, so nothing forces the spine to learn git there; projectServer has none, so it must. (A CLI convenience such as `grade accept --and-merge` that shells out while keeping the spine git-agnostic is a candidate future enhancement — not built ahead of any evidence of friction.)

`development → main` is the release boundary — the one place *released-product* semantic versioning lives (deliberately kept above the spiral layer; `sdlc` §7). Rebase is **not** used during a spiral (it would move the fork point); an optional rebase-onto-`development` *at Accept* for linear history is allowed but unnecessary — the merge bubbles document the spiral boundaries.

**Branch durability:** Accept/Park/Abandon all operate on the **durable repo** (§6), not just a container's local clone — so a parked branch survives container teardown because it was pushed before teardown. This is the coupling to §6's repo model.

### 4.4 Spiral identity / numbering (`sdlc` §7) → `state.json` fields
The spine stores, per project, birth-stamped and immutable:
- `global_spiral_index` — monotonic, **never reset**; the counter `open` increments and the branch/handoff names key off.
- `milestone` — current milestone id.
- `milestone_spiral_count` — incremented by `open`, reset by the spine when `milestone` changes.
- `milestone_completion_count` — incremented on `accept` of a build task, reset when `milestone` changes.

The lock lives here too (`{spiral, pid, acquired_at}`), written atomically (§3). The spine is the only writer; resetting the milestone counts is a spine operation triggered by a milestone-change transition (machinery deferred per `sdlc` §7 — start with one milestone and the global index).

**The spiral file (`spirals/<global-index>`) carries the footprint — it is not just a birth stamp.** Persisted at `open`, it records the spiral's durable identity *and*, per `sdlc` §9, the **footprint**: which specs, files, and ADRs its findings lean on — the record a parked spiral's staleness check reads on resume, and that lint validates. Built as a bare `{index, milestone, type, phase}` stamp it is **hollow** — it duplicates `state.json` and carries nothing §9 actually needs. (A clean-room build produced exactly that hollow artifact, precisely because this layer named the file without naming *what reads it*; the fix is to name its consumer (the consumer-audit, §7).) So: the spiral file exists to *serve the footprint*, or it collapses into a line of `state.json`. It must not be built to its schema alone.

### 4.5 The on-disk layout — `.grade/`

Everything the method puts in a project lives under one directory, **`.grade/`**, with a layout that makes the tracked/untracked split *structural* (four independent runs flagged the layout as unspecified — this names it):

```
.grade/
  operating/        # the operating layer — methodology, glossary, templates (Step-0, rebuilt per run)   [tracked]
  state.json        # the spine's durable record — counters, milestone, phase                            [tracked]
  spirals/          # per-spiral footprint files (§4.4)                                                  [tracked]
  local/            # EVERYTHING off-git lives under this one subtree                                    [never tracked]
    store/          #   the off-git store — Gather buffer, backlog, ideas (projectServer §1)
    pool/           #   groomed anchors + their blocked-by edges (the graph Groom authors — sdlc §1)
    handoff/        #   parked-spiral handoff docs (agent-guide §8)
```

Locks (`state.lock` and friends) are transient, live beside what they lock, and are never tracked. The `.gitignore` for `.grade/` is two lines: `.grade/local/` and `.grade/**/*.lock`.

**The `.claude/` client surface is deny-by-default, allowlist the method's own material.** The gate-command files are the permission-tripping human-fire surface and **must be tracked** — a clone that arrives without them has human gates with no presence-guaranteeing route, and the agent reaches them through the bare CLI instead (the failure a prior run demonstrated). But session detritus, auth, and local settings under `.claude/` must not be. Deny-by-default is the correct posture because the layout is a *vendor's* — the harness adds directories on its own schedule, so a blocklist goes stale while an allowlist only fails closed (the same reasoning that makes `.grade/`'s single ignored parent safe). Concretely, in the adopter's baseline `.gitignore`: ignore `.claude/*`, then re-allow `!.claude/commands/` and `!.claude/settings.json` — **contents form (`.claude/*`), not bare `.claude/`, because git will not descend into an excluded directory and negations under it never fire.** `.claude/settings.local.json` is never allowlisted, so it stays untracked with no line. *(This is the gitignore ruling referenced by the adopter baseline in `brownfield.md`: it is what rides the greenfield seed commit.)*

`.grade/config.json` (scaffold-written configuration) sits at root, **tracked**. The scaffold also writes the **`.claude/` client surface** — the gate-command files and the permission allowlist (NOT skills — skills are operating-layer, owned by M1's materialization; the scaffold never seeds or clobbers them, §7 Step-0 dividing line) — outside `.grade/`; it is part of the scaffold's output and of the adoption checklist (§7), and the allowlist is only true once the tool is installed (below).

Three deliberate choices, stated so they aren't re-derived:
- **`state.json` is tracked.** It is the one machine-written file that crosses the tracked line, on purpose: the milestone record must survive a clone, or "M4 closed, M5 current" lives nowhere a cold reader can recover it — the exact continuity failure the method exists to prevent. The spine remains its only writer.
- **All off-git content nests under one ignored subtree (`local/`).** Enumerating ignored subdirs one by one (`store/`, `pool/`, …) breaks the day a run adds a new one and forgets the ignore line; a single ignored parent makes that leak structurally impossible. This matters doubly because the bootstrap provisioner (`New-Workspace`) copies **folders, not git** — a reproducibility run is only valid if the source tree physically lacks `local/` (see `launch/RUNNING.md`; the manifest provisioner clones, so only committed state travels there).
- **The pool is off-git — for now.** Same reasoning as the store: live working state that churns and would conflict across machines. If portfolio use ever demands the *authored* graph (anchors + edges — durable Groom intent) be shared while its *computed status* stays local, split it then — not ahead of evidence.

---

## 5. Reference stack

- **Language:** C# / .NET (SDKs 8, 9, 10 available in the container; target **net10.0** where possible, unless a spiral decides otherwise).
- **Tests:** xUnit. "f2p" = compiles and fails for the intended reason, in this stack.
- **Layout:** `src/<Project>/` and `tests/<Project>.Tests/` side by side, one test project per source project.
- **Gate substrate:** Claude Code slash commands for the two human gates; the C# spine behind them for enforcement.
- **Technical context is declared in the project** (a `stack.md` or equivalent) so a fresh agent never picks a language in a vacuum — that mistake (Python tests in a C# project) was real and is `agent-guide.md` §5's concern; the tool's part is ensuring the declaration exists in the scaffold.

---

## 6. Environment, the repo model & permissions (infrastructure under the tool)

*(This is the "not yet owned" environment material — homed here until it earns its own `environment.md`.)*

**The repo model (settled — was open in 0.4.12): one durable repo per project, plus a one-time template.**
- Each project **is one git repo** (`main`/`development`/`spiral/*` — §4.3), and that repo is the **single durable source of truth.** It lives somewhere persistent independent of any container.
- A **new** project is **scaffolded once from a template** (a cookie-cutter: skeleton, given decisions, `stack.md`, corrected `settings.local.json`) which produces the durable repo's first commit. The template is used at birth and forgotten — it is **not** a second repo the project stays coupled to. (This dissolves the old "seed vs. working-copy two-repo" question: there is one repo; "seed" just meant "the template, once" and "the durable repo, thereafter.")
- A **session** clones the durable repo into the working copy, works on a `spiral/*` branch, and **pushes back** to the durable repo (Accept merges to `development` and pushes; Park/Abandon push the unmerged branch so it survives teardown). The container is transient; the durable repo persists; nothing durable is lost because it was pushed.
- **Where the durable repo lives:** a **local bare repo is the floor** (no network, survives teardown, a dormant project is just files) — and an **optional remote push is a `projectServer`-mediated uplift** (backup, multi-machine, team). Same shape as the off-git store: local is the floor, remote is the optional uplift, nothing has to be reachable for a dormant project to survive.

**Container & seeding.**
- **Image:** Ubuntu 24.04 multi-SDK (.NET 8/9/10 + Python + Node + Claude Code CLI). Polyglot on purpose; the *project's* `stack.md`, not the image, decides the language.
- **Seeding:** `/source` is a **clone of the durable repo**; `/workspace` is the working copy. The entrypoint populates `/workspace` from `/source` **only when the workspace is empty** — so a *resumed* project is never clobbered. (A past run went "toast" partly from seeding/over-write hazards; the empty-guard is mandatory.)
- **Consolidation-before-teardown:** because only pushed state survives, the tool must **guarantee** that Accept's merge, Park's branch-push, and the f2p→p2p consolidation all land in the durable repo *before* the container is torn down. (The *guarantee mechanism* is open — §9.)

**Atomic state under suspend:** every `state.json` write is temp-file + rename; the lock is PID-stamped and self-healing, so a Ctrl-Z-then-killed process leaves a *detectable* stale lock, not a corrupt file or a wedged project. **Substrate qualifier (from a clean-room run):** temp+rename is fully atomic on overlayfs/native filesystems, but on **9p-class mounts** (e.g. WSL2 Windows bind mounts) `File.Move(overwrite)` is *not* a single atomic replace — it briefly exposes a transient empty/missing destination during the rename (never partial content; all such tears are length-0). The writer stays sound on both; the **reader must tolerate the transient window** — a bounded-retry reader (empty/missing → retry, since the writer never publishes empty) closes it on 9p and is a no-op cost on native FS. Known substrates: overlayfs/native = atomic; 9p = transient window. The substrate probe is a run-once, default-excluded test category — verify on a novel substrate only; memoize, don't re-research.

**Permissions (the slowness fix):** the allowlist frees the *reads* and gates only the *authoritative writes*. Both prior branches shipped a tiny allowlist and the agent waited on approval to *read a folder*. Correct posture: `Read(*)`, `ls/cat/find/grep/head/tail/git status|diff|log`, and `dotnet build|test|run` are **free**; only the spine's gate-crossing writes prompt. A corrected `settings.local.json` ships in the template so this never regresses.

---

## 7. The bootstrap work list (ordered; dissolves once the pipeline runs)

The opening backlog that gets a repo to a working, flowing pipeline. *Not* a roadmap — after the loop runs, normal Gather/Groom (in `sdlc`) produces the real work. There are two **profiles** — clean-room and brownfield — that share everything except their first steps.

**Step 0 (both profiles) — materialize the operating layer from the spec.** *Before any code*, write the project's operating docs and skill files **from the GRAD+E spec** — the per-phase skill files (Research / Act / Determine — the agent-run phases; Gather/Groom are human), the templates, the glossary, and a project methodology doc. This is **rebuild-from-spec, per run** (not injecting a frozen kit): re-deriving the operating layer *stabilizes the target before anything is built against it*, and the re-derivation itself surfaces spec gaps early (it's a quick, high-leverage win — confirmed by a run hitting underspecified seams it had to interpret mid-build). **Invent nothing beyond the spec.** This is the corrected lesson from the CLI/app branch, whose actual first move was exactly this — but *without* its surfaces-before-agents ordering.

> **What a scaffold *command* may seed — and the line that keeps it honest.** A later convenience command (e.g. `grade init`) may materialize the **mechanical floor**: the directory skeleton, an initial `state.json`, the project's `stack` declaration, and the CLI's *fixed* interface (the gate commands + permission settings — content that is true regardless of which spec version is current). It must **not** seed the **operating layer** above — skills, templates, glossary, methodology — because that is spec-*interpreted* content, and Step 0 rebuilds it from spec per run; shipping a fixed operating-layer kit is exactly the frozen kit this step refuses. The dividing line is **mechanical/version-independent (scaffoldable) vs. spec-interpreted (rebuilt per run)**. The command stays **git-agnostic** — it populates files; `git init` and the first commit are a separate explicit step (keeps it testable in a plain temp directory). *(Established by a clean-room build; a field with no stated reader, or a kit with no stated rebuild-trigger, is how frozen cruft enters.)*
>
> **The seed counters are part of the command's surface.** For the **bootstrap-reflect** and **brownfield-adoption** cases, `grade init` must accept the seed counters — `--global-index`, `--milestone-spiral-count`, `--milestone-completion-count` — so the spine's milestone state can be initialized to *reflect prior (human-labeled) closure* rather than starting from zero. These flags are the **only production path** to the spine's `Initialize` seed parameters; without them the seam is reachable from tests alone — a hollow consumer the consumer-audit rejects (below). Seeding counters is mechanical/version-independent, so it belongs to the scaffold command, on the right side of this note's own dividing line.
>
> **Adoption completes with installation.** The mechanical floor is done when the tool is reachable by its **designed invocation shape**: packed and installed so bare `grade <verb>` is the literal invocation, and the scaffolded allowlist and command files match real commands on arrival. Two client facts ride this: the scaffolded **gate-command files state their argument rule** — *no argument → ask the human; never default a gate verb's parameter* — and the client registers command files **at session start**, so restart the client session after any scaffold or the surface stays invisible.

**Step 0b (brownfield only) — adopt the existing code.** Classify inherited tests (`p2p-unverified` / `p2p-quarantined`), write `vision.md` as `status: inferred`, establish gitflow shape over the existing history. See `brownfield.md`. (Clean-room skips this — there's nothing inherited.)

**Then the loop (both profiles), inner-to-outer — never surfaces first:**
1. **Build the state-access layer** — atomic writes + PID-stamped self-healing lock, with its proving tests (rebuild from the properties in §1, not a port). Everything writes through this.
2. **Build the spine** — the typed state machine + operational models, wired to write through step 1. The spine **refuses illegal transitions** and **holds the gate policy** (§2, §4.1); numbering lives here (§4.4).
3. **Build the lint** — legal-transition checking; tell spiral types apart by phase-profile.
4. **Build the control surface (§2)** — the skill/command/spine split: skill files (knowledge), gate commands (the human-fire surface for blocking and permissive human gates), spine behind them.
5. **Wire spiral-open authorization end to end** — `open` as one atomic, spine-enforced, policy-gated transition. Now the pipeline runs. *(The `open` git-effect — whether firing `open` creates the `spiral/<index>` branch, or the agent creates it from the index `open` returns — is part of the verdict→git seam, **now settled in §4.3**: on the CLI/local path git stays **prompt-instructed** (the spine performs no git at all), so branch creation at `open` is a separate prompt-instructed step too; the projectServer-routed path is spine-driven, for the structural reason §4.3 gives.)*

**Surfaces last.** The project-server UI (`projectServer.md`) — which sets the gate policy and handles Groom/Determine and permissive-gate escalations on Research/Act — is the **outermost shell and is built after the loop is stable**, never before. (the CLI/app branch built its dashboard second, before the agent loop; that ordering is the exact inverse of the nesting model and the thing it corrects — `overview.md`.)

> **The bootstrap can't mechanize the boundary that bounds it.** Milestone-close is a spine transition (`sdlc §7`), but the spine isn't born until step 2 — so the milestones that *build* the spine have no machine to close them. Their boundaries are **human-labeled** until the spine exists; when step 2 lands, the spine **initializes its milestone state to reflect that prior closure** (the global index and per-milestone counts start from "entering this milestone," not from zero) rather than pretending the bootstrap milestones never happened. **The exception's reach is exact, and ending it is an *act*, not a lapse:** it covers only the milestones up to and including the spine's own construction — and it **ends the moment `grade init` works.** At that point the build **adopts itself under its own spine**: run `grade init` on this repo with the seed counters (above) reflecting the bootstrap closure, then route every subsequent milestone through the spine. *"Human-labeled until the spine exists" is not a license to keep hand-labeling after the spine can track.* Determine surfaces the adoption at the capability-birth verdict (`sdlc §3`); a one-time bootstrap seam the build is expected to *close by adopting*, not to leave quietly open.

**Process guard (mechanizing `agent-guide.md` §1):** the decisions in this document are **given.** Every prior build re-audited the method instead of building. A gap found mid-build goes to Gather; it is not the opening spiral.

**Two standing audits (run before building; re-run as the spec grows).** Both catch the same failure — a name with nothing real behind it:
- **Consumer-audit** — every artifact the spec describes must name *what reads it, and why*. An artifact with no stated consumer is **not built**: an unread field, a schema nothing loads, a validator nothing calls is cruft shipped as weight. (The spiral-file rule of §4.4, generalized to *every* artifact.) **A test is not a sufficient consumer for an artifact whose stated purpose is production.** An artifact reachable *only* from a unit test — no production caller, no CLI flag, no route that exercises it — is **hollow**, and the audit rejects it exactly as it rejects an unread field: "a test reads it" satisfies the letter of "name what reads it" while missing the point.
- **Cruft-audit** — every named concept in the outer-layer specs must have a **method-level definition**, not merely a prior run's UI vocabulary. A noun that lives only in an evidence table is cruft and must never become a build precondition. Re-run this over **every** component / operational-model table, not just the one where a stray noun was first caught.

---

## 8. Parked / optional machinery

Demoted from earlier versions; build only if practice shows a need. None of these are method — they're optional enforcement.

- **Heavier verification beyond f2p→p2p** — promotion ceremony, version-stamped tests. The `sdlc` §5 lifecycle covers the useful part without it.
- **Epistemic-style change tracking** — a per-decision "thrash" gauge. Interesting, not necessary.
- **Anything resembling "contract"** — the object the method *removed* (`sdlc` §5). Do not reintroduce it as a tooling concept; it leaked in once and distorted the design.

---

## 9. Open questions (tooling)

- **The git model — settled (§4.3, §6):** gitflow with spiral-as-feature, one durable repo, merge/keep/never-merge, no reset, findings off-git. What *remains* open is narrower → the next bullet.
- **Consolidation-before-teardown — the guarantee mechanism.** The *model* is decided (one durable repo; Accept/Park/Abandon push before teardown; only pushed state survives). What's open is *how the tool guarantees the push happens* before an ephemeral container dies — and the consolidation rhythm itself (the f2p→p2p "refactor in properly" step and broader file folding: a step? a periodic spiral?). Design the consolidation step and the teardown-guard *together* — they're one problem. Feel the accumulation first; don't pre-build the rhythm.
- **f2p-validation strictness.** Asserting a test "failed for the *intended* reason" (not incidentally) is mechanizable for compile/run/fail but hard for "the right assertion." How strict the gate can be without false rejections is open.
- **Milestone machinery** — **built and proven** (proof-bearer: Alpenglow — seeded `init`, close transitions, counts reset, three human-fired closes). The §4.4 spiral files are **under consumer review**: a full run satisfied the footprint by git computation alone, and by this spec's own rule a file with no consumer collapses into a line of `state.json` — audit before the next cut rather than build to the schema.
- **Pre-authorization tokens.** The shape of a batch token a human grants ahead of time for unattended runs (§2) — where it's stored, how the spine checks it, how it's scoped — is unbuilt and is the seam to `projectServer.md`.

---

## Lineage (brief)

This layer is the salvage of two earlier branches — one's spine, the other's atomic-access — assembled behind the flowing control surface that neither built. It exists to make the method *enforced* for one project; it adds no method of its own (that's the test it must pass). When `sdlc` changes, this changes to match; when the implementation changes, `sdlc` does not.
