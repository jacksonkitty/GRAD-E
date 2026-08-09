# Run kickoff — template

The prompt that starts a **method run** — a spiral, a milestone, or a spike — as distinct from provisioning the workspace.

Fill the brackets. Keep it neutral and minimal: bare decisions, no praise, no rationale the agent can lean on instead of the docs, no internal finding-names.

**What this prompt is for, and what it isn't.** It carries the things the spine can't enforce and the docs can't know: **where the roots are**, **what the work is**, **where to stop**. It does *not* restate conduct — `agent-guide.md` governs that, and duplicating it here is how the two drift apart. It does not exhort the agent to respect gates it structurally cannot forge.

---

> **{{Run name}} — kickoff**
>
> **Roots.**
> · **Method** — `{{method root}}` — read it; never author it. When an instruction below says `sdlc.md`, it means the copy here.
> · **Work** — `{{work root}}` — this is where you build. Your shell should already be in it.
> *(Single-root run — the method and the work are the same tree? Say so, and give the one path.)*
>
> **Read first, in order:** `docs/sdlc.md` (the method), `docs/agent-guide.md` (your conduct — it governs; this prompt does not restate it), `docs/engineering-constitution.md`. For a construction/reproduction run, also read `emerge/overview.md` (the map over the whole set), **`emerge/roadmap.md` — and in it, the exit criteria for the milestone you are entering, plus the arc exit criteria** (the roadmap is the single authority for what each milestone builds and what closes it), and **the shell specs your milestone's read-set names** — `emerge/overview.md` carries a per-milestone read-set table; read what that milestone needs and leave the rest until you reach it. *(Reading a shell three milestones out does not make this milestone better; it invites building against a surface you have not earned.)* For an adopt run, read `docs/brownfield.md` instead.
>
> **Exit criteria are given, not derived.** Read the criteria for your milestone before you claim it is closeable. If you cannot find them, that is a stop-and-ask, not a licence to reconstruct them from what has been built — a self-derived criteria list passes by construction and proves nothing.
> `vision.md` and `stack.md` are **given** — read them, never author them. If either contradicts what you actually observe, stop and report it.
>
> **The work:** {{the milestone/spiral}}.
> **Stop at:** {{the boundary}}. Do not invent work past the groomed edge.
>
> **Autonomy:** {{always-ask / autonomous}}. Report and wait at {{each milestone boundary / each open fork / each anchor-forming call}}.
>
> **Two things the spine can't catch, so they're on you:**
> · If the unit you were handed is **mis-scoped**, stop and name it. Don't silently re-cut it.
> · Where a spec is marked **provisional**, build to it — and correct it against what you observe. Resolve open forks against evidence; don't guess them in.
>
> **First action:** read the sources, {{materialize what the first step needs}}, then **report your understanding and stop** for the go before opening the first spiral.

---

## Variants

**Resume (cold).** Add: *"A prior session did {{what}}. Rely on no memory of it — re-verify {{the exit criteria / the state}} cold against the artifact before you continue."* The point of a cold resume is that it re-derives rather than trusts; say so explicitly or you get a warm agent wearing a cold hat.

**Spike (research-only).** Replace **The work** with: *"This is a **Research-only spike** — explore and plan, do not build. Produce {{a task list with suggested ordering / the finding}}, and name blockers as you find them. Report and stop at Determine for my verdict."* No f2p is registered; the human Determine gate is the proof (`sdlc §8`). Note the spike still has to reach Determine — a report that says "stopping at Determine" while the spine says Research means the transition was narrated, not fired.

**Adopt (your own project, not `grade`).** The Roots block is doing real work here — method and work are genuinely different repos. Also name explicitly that **the build target is the work repo**, or the agent will assume the repo its shell is in is the thing to change.

---

## Operator notes (for the human driving the run — not the agent)

- The human fires what the agent can't: closing a milestone, and policy changes — through the **human-actor surface** (however the run's CLI/server expresses it; the exact signature is a run-local detail, not mandated). Escalation is the human's; the agent never de-escalates.
- A clean-room run **derives** spirals from the spec's build sequence (`tooling §7` and the roadmap are the sources). "Run from spec" is **not** "hand-groom." The human *ratifies* anchor-forming calls at the boundary; it does not pre-size every spiral, and it never lets the agent self-groom.
- A per-run **roadmap that reconciles the spec sequence with any shell-split is required**, not optional (see `emerge/roadmap.md`).
- **Verify claims against the spine, not the report.** An agent's prose ("I'm stopping at Determine") is a claim; `grade status` is the record. When they disagree, the spine is right.
- Surface the genuine human-decisions; suppress the mechanics.
