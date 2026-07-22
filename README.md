# GRAD+E

**A lightweight software development lifecycle for one developer with too many projects.**

It runs with a notebook and git. Tooling only *enforces* it — it never decides anything for you.

---

## The problem this solves

You have a dozen projects you started and meant to come back to. Some are good ideas. Some are half-built. All of them have gone quiet, because every time you return to one, you spend the first day just reloading context — *what was I doing, why is this file like this, what was I about to try next* — and most days you don't have the day to spare. So they stay dormant.

GRAD+E is a discipline that keeps a project **resumable**: by you in six months, or by an AI agent tonight, without either of you having to reconstruct what was in your head at the time. The intent is written down before the work starts, the proof is a test, and every unit of work leaves the project in a state you can walk away from and pick back up. The point isn't speed. The point is never losing a project to the cost of coming back to it.

**The primary output of every iteration is knowledge; working software is the byproduct.** That line is the whole thesis, and everything else follows from it.

A feature is never simply *done* or *undone* — it sits at a level of clarity, and that clarity is **earned by working on it**, not decided up front. Each pass sharpens what the feature is actually for; and once a feature is fully understood, implementing it is nearly trivial. The hard part was never the code — it was knowing precisely what the code should do. So knowledge (the primary output) and working software (the byproduct) aren't in tension: the first *causes* the second, cheaply.

This is why **over-specification is the antipattern** — especially with agents. The temptation, once you believe clear features are trivial to build, is to specify everything in advance and reap the easy implementation. But you cannot clarify what you haven't yet worked through; specifying M5's details at M1 isn't rigor, it's guessing dressed as rigor, and it will be wrong in ways you can't see yet. Early looseness is *honest* — it admits what isn't known. And in the agentic world the danger sharpens: hand an agent an over-specified frame and it fills it precisely and fast, manufacturing confident code on premature understanding — *"code shipped faster than anyone understands it,"* which is exactly the failure this method exists to prevent. A human over-specifying wastes their own time; an agent over-specifying produces comprehension debt at scale.

So the discipline is **just-in-time clarity**: understand each feature exactly as much as the work so far has earned — no less (or the work won't hold together) and no more (or you are guessing on the agent's behalf). Code you can't safely change is not an asset, and an agent producing it faster than you can understand it is producing nothing.

---

## What it is

Three ideas fused: **Spiral** (do the riskiest unknown first), **Spec-driven** (work begins from short written intent), and **TDD** (a test proves a claim).

There are only two objects, with nothing between them: a **spec** (what you want) and **tests** (what proves you have it).

The shape is a funnel, a loop, and a seam:

- **The funnel** *(human)* — **Gather** everything into an always-open buffer, then **Groom** one item into a sized, loopable unit of work. The human owns all of this. An agent never decides what's worth doing or how big a piece of work is.
- **The loop** *(one spiral, fixed order, variable weight)* — **G**ather the groomed work → **R**esearch (do the riskiest unknown first; for build work, write the failing test and watch it fail) → **A**ct (make it pass, refactor) → **D**etermine (the agent verifies and *proposes*; the human renders the verdict). The pipeline is always G-R-A-D — that's what makes it a lifecycle and not just notes — but how much each phase carries varies with the work.
- **The seam** *(human)* — **E**valuate: does this still matter, before you start the next one.

A spiral ends in one of four verdicts — **Accept** (merge it), **Park** (set it down, resumable), **Abandon** (drop it, keep what you learned), or **Send-back** (not done, same branch) — and it's the *Park* and *Abandon* verdicts, done honestly, that make a project safe to leave dormant.

**Authority is constructive, not subtractive.** The spine is a typed state machine that refuses illegal transitions *and refuses an agent-actor at every human gate*. "Done" isn't a discipline you maintain — it's a state the machine won't let an agent forge. Most agentic workflows invert this: they trust the output and add review as a tax. This one presumes machine work needs human ratification and builds the gate into the structure.

The system is built as nested shells, smallest first: the **method** (followable by hand), then **tooling** that enforces it, then a **project server** that runs it across a portfolio. You adopt them in that order, and you never have to rebuild a smaller one to get a bigger one — each is a real, smaller implementation of the next one's contract.

For the full method, start with `sdlc` (the lifecycle). If you're building or reproducing the tool rather than just adopting it, `emerge/overview` maps the whole document set.

---

## The onboarding ladder

This is the honest part. The levels are the nested shells turned into a path, and each rung is a **bigger** commitment than the last — that's deliberate, not a flaw. Below each level is its real status **today**.

### Level 0 — You've heard of GRAD+E
Nothing to do. *Status: you are here.*

### Level 1 — Learn the method
Read the docs. (A video walkthrough and a set of pencil-and-paper exercises are planned — the exercises matter most, because they're where the discipline gets into your hands before any tool lets you skip it.)
**Status: partial.** The documents are real and complete. The video and exercises don't exist yet.

### Level 2 — Run it with tooling
Install the `grade` command-line tool and start running spirals on new or existing codebases. The workspace scripts in this repo give you an isolated environment with the toolchain baked in, so an agent can run a spiral without touching your real files.
**Status: reachable today, the hard way.** A clean `dotnet tool install grade` from a public feed doesn't exist yet — for now you get the tool by rebuilding it from the specs (see *Running the tooling*, below). Once you have it, running spirals genuinely works, in a container or natively. **This level is the real adoption filter** — it asks for .NET, the discipline to run the method honestly, and (if you containerize) a container runtime. Most of the commitment is here. Clearing it is the hump.

### Level 3 — Run a portfolio
Stand up a project server (`grade serve` — the same tool, now hosting a portal) and add your projects to it, so you can see and drive the whole portfolio in one place.
**Status: the server works; a shared portfolio doesn't exist yet.** The board, the funnel (Gather → promote → Groom → Ready), registration, and the verdict controls are all built and proven. But `grade serve` is **rooted in the folder you run it from** — its registry is that project's local list, and moving to another folder gives you a *different board*. Each server is its own island. One standing service owning a shared registry — a real portfolio, the same regardless of where you stand — is the next milestone, not a shipped feature.

### Level 4 — Make it your daily knowledge system
Add a personal knowledge store, integrate it with the project server, and bring your projects fully under one roof.
**Status: floor built, tier aspirational.** `grade knowledge` captures locally to a persisted path today — enough that a run's findings survive the run. The standing, queryable, cross-project store that outlives individual projects is designed and unbuilt.

### Side quests *(off the main ladder)*
Everything here is optional and only matters once you go past "one developer, present, on their own machine" — which is the case the method is built around:
- **Auth** — a machine key, and deeper trust models, for unattended or shared use.
- **Multi-user / team support.**
- **Dashboarding and reporting.**
- **Time tracking.**
- **The runner** — a system that runs spirals across projects in isolated containers, unattended. Its *behavior* is built and unit-proven against a container abstraction; real unattended operation on a live host is what remains. This is a side quest, not a level: it's "I want it to work while I'm away," which is the trust-beyond-a-present-human case.

---

## The two gates

Everything above Level 1 is held back by exactly two things — not a gradual fade, two named gates:

1. **Distribution.** Packing and installing the tool is an M2 exit criterion and works today, in-run. What remains is **publish-to-feed** — a bounded task. Clearing it gives you a real *adopter* path to Level 2, and because the server is folded into the same tool, it hands you Level 3's tooling at the same time. (The rebuild-from-specs path that exists today is really a *contributor* path; it's heavier than adoption should be.)
2. **The shared registry.** The per-project store is built — including the queryable "what's ready to work on" shape. What's missing is the **shared, machine-level registry** that makes a portfolio real rather than per-folder: one standing service, one true board, projects with status, knowledge that outlives any single project. That's the wall in front of Level 3's portfolio and all of Level 4.

If you only remember one thing: **today the method reaches Level 1 and Level 2, with a real taste of Level 3. The shared registry is the frontier.**

---

## What's in this repo

**The method documents** *(the specification, currently v0.6.11)* —

The tree is split by *who needs it*:

**At the root — start here.**
- `grade-onepager` — the general method on one page (domain-general).
- `gdd-onepager` — the same, specialized to software (spec + tests, gitflow).

**`docs/` — the general-use set: what you need to run the method on your own work.**
- `sdlc` — the lifecycle itself, followable by hand.
- `agent-guide` — the operating manual for an AI agent driving the loop.
- `engineering-constitution` — the standing engineering values underneath it all.
- `brownfield` — how the method enters a codebase that already exists.

**`emerge/` — the construction arc: what you need to *build or reproduce* the tool (an adopter never opens these).**
- `overview` — the map over the whole set.
- `tooling` — the middle layer: the method enforced, for one project.
- `projectServer` — the outer layer: the method at scale, across a portfolio.
- `runner` — the unattended execution layer (behavior built; live host deferred).
- `roadmap` — the milestone arc, the version model, the planning hierarchy.
- `templates` — the starting shapes (vision, stack, work-item, ADR, loop-prompt) filled at project start.
- `side-quests` — the deferred register: what's off the main path, and why.

**`enhance/` — the post-construction layer: read *when reached* (M4.5+), never by a construction agent.**
- `README` — the saga conceptual overview: the four-arc grid, the fractal-as-rhyme, the diagonal.
- `flow` — the flow-management layer: persistence is not management; the runner as active flow-orchestrator.
- `roadmap-moonshot` — the moonshot arc (M4.5→M8): build and scale the ecosystem. *(native resident)*
- `roadmap-life`, `roadmap-future` — the far arcs (M9→M16): BYOP work, then testing the saga. *(borrowed here until each gets its own home)*

**`launch/` — how to actually run it:** `RUNNING.md` (the full walkthrough), `kickoff-template.md` (the prompt that starts a run), and `populate.md` (the prompt that interviews you to fill `vision.md`/`stack.md`).

**`examples/` — ready-to-copy fill-in files:** blank `vision.md` and `stack.md` to copy into a new project. (`emerge/templates.md` is the *reference* — the shapes plus the guidance behind them; `examples/` holds the blanks you actually fill, and `launch/populate.md` is the prompt that fills them.)

*(One nuance on `emerge/`: it holds the construction specs an adopter never reads — but `templates` is the exception, since you fill `vision.md`/`stack.md` at project start whichever path you're on. It sits in `emerge/` because it's authored alongside the construction docs; an adopter reaches into it for the fill-in shapes and ignores the rest.)*

*(Held back, never shipped: `deepNotes` — the design-why commentary — and `findings` — the run evidence log. Both live in the overseeing thread, not the repo.)*

**The workspace scripts** — PowerShell that provisions an isolated workspace for running a spiral: a container with the full toolchain baked in (.NET, the agent CLI, the environment fixes), your source cloned so the agent works on a copy and can't corrupt the original, and the working output on your host so a crash loses nothing. This is how you let an agent run a spiral safely. The tool also runs natively if you'd rather not containerize.

---

## Running the tooling

The tooling runs an agent against a repo — source cloned, the agent working on a copy, your originals untouched. There are **three scenarios**, and they differ in only two knobs: **what you point the source at**, and **what you tell the agent to do**.

1. **Pioneer.** Advance `grade` against docs that don't yet describe what you're about to hit — the friction *is* the point; this is the run that finds the gap. Source from your **working clone** (the newest specs you have).
2. **Verifier.** Build the same thing again, cold, against docs that *do* — because the pioneer's friction got baked into `sdlc` and `tooling` in between. It should be easy, and easy *is the result*. Source from a **clean clone of what you published**, because the question it answers is *did the published docs alone suffice?*
3. **Adopt GRAD+E into your own project.** Apply the method to your own work, new or existing — the method docs are the payload, your project is the work repo; for existing code the agent works from `brownfield`. Heavier today (you rebuild `grade` from spec first); the path the packaged install will make easy.

> **The tool is packed and installed per run** as part of M2 adoption (no public feed yet), so every scenario still rebuilds `grade` from the specs.

**The private layer never travels.** The local evidence log (`findings.md`) and `deepNotes.md` live in the overseeing thread where run experience becomes doc changes — not in the repo, not in any workspace, not in any scenario. There's nothing held back in a checkout to leak, so what separates Pioneer from Verifier is *which specs the run gets*, not which contents: your working clone (possibly ahead of origin) versus a clean clone of what you published.

**Full walkthrough — prerequisites, the step-by-step, the flags, the kickoff prompt, and the per-scenario source/spec table — is in [`launch/RUNNING.md`](launch/RUNNING.md).** The honest one-line summary: read `overview` then `sdlc` to get the loop in your head, provision a workspace for your scenario, and let the agent rebuild `grade` from the specs and run your first spiral. That puts you at Level 2 — spirals run, projects stay resumable, and they stop going dark.

---

## Status & honesty

This is a working method, not a finished product, and it's deliberate about saying which is which.

**The construction arc is complete, and it was proven twice.** Two independent clean-room runs — a fresh environment given nothing but these documents — rebuilt the tool from scratch and ran the full arc: the method materialized into an operating layer, the spine that enforces it, the project server and its human surfaces, and the runner plus local knowledge capture. Every gate held. The second run confirmed the first *and* proved that a capability added to the spec afterward induced the intended build from the spec text alone. That's the evidence these documents reproduce and the discipline survives without a human watching every step.

What's solid: the method itself; the tool that enforces it; running spirals on a single project; the funnel, the board, and the verdict gates; and the present-developer-on-their-own-machine case the whole thing is built around.

What's still ahead: publish-to-feed; the **shared registry** that turns per-folder servers into one portfolio; the standing knowledge store; native desktop surfaces; and real unattended operation of the runner on a live host (its behavior is built, the live-host membrane isn't). These are designed in the open, and several have a proven floor, but a floor is not the finished tier, and the docs never pretend otherwise.

What's deferred on purpose: hardening and real auth. The method assumes a present human as the backstop. The day the work runs while you're away is the day those stop being optional — and that day is a side quest you opt into, not a step on the main path.
