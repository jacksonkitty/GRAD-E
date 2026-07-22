# GRAD+E — Templates

**Version:** 0.6.11 · optional starting shapes, not mandatory paperwork

These are **available shapes**, used when warranted — not a per-spiral checklist. The method runs with intent + tests + the rare note; most spirals touch none of these. They're translated from the v0.4 set, with the dead vocabulary removed (no `contract`, no epistemic `MAJOR.MINOR` version, no five-outcome determine) and the current model folded in (the four verdicts — Accept/Park/Abandon/Send-back, the last non-terminal — the global spiral index, the staleness footprint). Use what the work actually needs.

---

## `vision.md` — the project's written intent (always thin)

A handful of one-line intents that anchors point back to. Not a document to maintain; a short statement of what the project is for. **Given to a run — read, never authored by the agent.**

```markdown
# Vision: {{Project}}

{{One sentence: what this is, and who it's for.}}

## The problem it exists for
{{The pain, concretely — what's bad today, for whom, and why it stays bad. Not the solution.}}

## {{Intent — a claim, in a few words}}
{{Two or three lines. What this commits to, and — more useful — what it refuses.}}

## {{Intent}}
{{...}}

<!-- status: authored | inferred  (inferred = reconstructed for a brownfield adoption; see brownfield.md) -->
```

**Shape.** Thin — a handful of intents, each a heading plus a few lines; if it's growing, it's becoming a document to maintain, which is the failure this file is designed to avoid. Each intent must be something a spiral can point back to at Evaluate ("does this still matter?") — if nothing could contradict it, it isn't earning its place. Prefer refusals: *"no more ceremony than earns its keep"* is an intent; *"high quality"* is not. Written before the work, not derived from it — a vision reverse-engineered from what you built measures nothing. If a spiral's work serves no intent here, that's a finding: either the work is wrong or the vision is incomplete. Surface it; don't quietly do the work anyway.

---

## `stack.md` — the declared facts about where a run executes

Required by the scaffold (`tooling §5`). The stack is a property of the **machine** — set by the base image, or by the host you run natively on — not a per-spiral choice. **Given to a run — read, never authored by the agent.** If it contradicts what the environment actually provides, the run stops and reports rather than working around it.

```markdown
# Stack — {{where this run executes}}

- **{{OS / base}}** — {{e.g. "Linux container, Ubuntu 24.04" or "Windows 11 host, native"}}
- **{{runtime + SDK versions}}** installed; target **{{the framework this project builds for}}**.
- **{{test framework}}** for tests.
- {{Other runtimes present but not the default stack — name them so the agent doesn't assume they're the target.}}
- {{**Quirks already handled.** Anything configured at image-build or host-setup that would otherwise look like a code bug.}}
- {{**Hard limits.** What this environment structurally *cannot* do — not "hasn't yet," but can't.}}

<!-- status: authored (given to the run, not agent-composed) -->
```

**Shape.** Facts, not preferences — what *is*, not what you'd like. The last two entries earn the file: **quirks-already-handled** stops an agent burning a spiral diagnosing your environment (the locale/ICU case), and **hard-limits** stops it reporting a defect that isn't one (the WPF-can't-build-on-Linux case). If you run in more than one environment, each gets its own stack file — one file describing two machines describes neither.

---

## `work-item.md` — a coarse, optional anchor (milestone-ish)

For a **substantial body of work that spans several spirals.** Made only when warranted, at Groom's judgment — *not* one per spiral. Spirals execute *against* it.

```markdown
---
id: {{kebab-case-id}}
question: "{{the question this work-item investigates}}"
intent: vision#{{section-anchor}}
status: groomed
type: task            # task | spike | refactor | migration | bug-swarm
footprint: []         # specs / files / ADRs this leaned on — checked on resume (staleness)
---

# {{Title}}

## Question
{{What we don't know, or what body of work this collects. Plainly.}}

## Findings
{{Populated as spirals run. Observations; revisable.}}

## Decision
{{Link to an ADR, once/if one is written. Often empty.}}

<!-- intent must point to a section in vision.md; a link leaving the project is invalid. -->
<!-- status: groomed | in-progress | parked | done | abandoned -->
```

---

## `adr.md` / `mdr.md` — a decision worth recovering (an emitted *artifact*, not an anchor)

Write one **only when a decision constrains future spirals** and would otherwise get relitigated. Typically milestone-level. Never required; a spiral may produce zero. The value is the **rejected alternatives** — they stop you re-arguing settled questions. These are *artifacts a spiral emits at Determine*, **not** anchors — you don't open a spiral to write one (`sdlc §1`).

**ADR vs MDR is provenance, and it's load-bearing:**
- **ADR** (Architecture Decision Record) — a **human** *architecture* decision that constrains future spirals. The agent **structurally cannot author one** (architecture is Groom's, the same way spiral-birth is). Human-written.
- **MDR** (Machine Decision Record) — the **same shape**, for a decision the **agent** made within **delegated execution scope** (e.g. "proved the surface over HTTP because the native UI won't build here"). Recorded for **audit and override**; explicitly **does not** constrain architecture. The `id` convention prefixes `mdr-`, and the body carries a one-line **provenance** note naming the delegation. Use an MDR (not an ADR) whenever the decider was the agent — never relabel an agent decision as an ADR.

```markdown
---
id: {{kebab-case-id}}        # adr-… for human/architecture; mdr-… for delegated/agent
scope: {{footprint tag for staleness indexing}}
status: active        # active | superseded
supersedes: null
superseded_by: null
date: {{YYYY-MM-DD}}
---

# ADR: {{Title}}        # or "MDR: {{Title}}"

<!-- MDR only — provenance: name the delegation that authorized this agent decision. -->

## Context
{{The question, the constraints, what was already off the table.}}

## Decision
{{The committed decision, stated plainly and atomically. A constraint for future work in this scope (ADR) / a recorded execution choice, not an architecture constraint (MDR).}}

## Rejected alternatives
{{What was considered and rejected, with reasons. This is the part that prevents relitigation.}}

## Consequences
{{What becomes easier, harder, or impossible.}}

<!-- To overturn: do NOT edit. Write a new record with supersedes: pointing here; set this one's superseded_by. -->
<!-- Keep these atomic — constraints, not chapters. -->
```

---

## `loop-prompt.md` — the autonomous (deferred-gate) run template

For unattended/batch runs (`sdlc` §8, the `autonomous` preset). The human pre-authorizes by selecting this mode and grooming the batch; the agent grinds; **the machine gates still hold — it cannot pass a red suite.** Replace the build/test commands for your project.

```markdown
You are a GRAD+E agent in autonomous mode. Complete one spiral and exit.

## Setup
- Read state from disk (current phase, the next anchor). Do not act on a remembered summary.
- If no spiral is active, take the next groomed anchor from the queue.

## Spiral (research → act → determine)
1. Research: do the riskiest unknown first; write the f2p test(s), validated RED
   (must compile, run, and fail meaningfully — this is a machine gate; a non-compiling
   or already-passing "f2p" is rejected). 
2. Act: implement until the f2p passes and the full suite is green (no regression —
   machine gate, inviolable).
3. Determine: if and only if the suite is green, fire Accept **through the gate verb** (the
   tool holds it as a deferred confirmation — you are not stamping it yourself) and commit.
   If anything is red, do NOT determine — exit non-zero. Never report red as green.

## Rules
- Human gates are **deferred** in this mode, not skipped: you still fire each one through the tool, the tool holds it, and the human's confirmation is owed and collected before the milestone closes. Machine gates are NOT deferred — you cannot pass a red gate.
- Do not modify tests or specs from other spirals.
- Escalate (stop and surface) on ambiguity; never de-escalate or self-authorize past a gate.
- Stop the loop on an empty queue or any failure. No retries.
```

---

## A note on these

The v0.4 set made these **mandatory and per-spiral** (every spiral got a work-item + contract + determination), which was part of the ceremony the method later cut. Here they are **optional and coarse**: vision is thin and always present; work-items and ADRs are milestone-ish and made only as needed; the determination record is dropped entirely (the verdict is the git effect plus any Gather write-backs, not a filed document). If you find yourself filling these out for trivial work, that's the signal you've overdone it — *notes faster than code = overdone* (`sdlc` §9).
