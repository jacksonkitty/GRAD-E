# GRAD+E — Brownfield Adoption

**Version:** 0.6.11 · how the method enters a codebase that already exists

Most of the document set assumes a **clean-room** start — an empty repo the method grows into. This document covers the other case: adopting GRAD+E into a project that **already has code and tests but no GRAD+E intent.** It is a distinct *bootstrap profile* (see `tooling.md` §7), not a different method — once adopted, the loop runs exactly as `sdlc.md` describes.

> **Two `grade init` contracts — this doc owns the second.** There are two worlds the verb serves, and conflating them is a blind spot. **(1) Self-adoption** — grade adopting *itself*: the construction bootstrap runs `grade init` on grade's own repo with seed counters reflecting the human-labeled bootstrap closure (`tooling.md` §7 — the bootstrap-seam blockquote and the seed-counter note). M-numbered, construction-only, one-time. **(2) Adopter init** — the *shipped tool* run against a project that isn't grade's own bootstrap. That is this document, and it is the contract exercised from **M5 onward** (standing projectServer up as its own project is its first use). The adopter init is **idempotent, never-clobber, lands-alongside** — it fills gaps, never overwrites, and the operating layer comes from the *installed tool*, not rebuilt from in-tree spec (the "never seed the operating layer" rule in `tooling.md` §7 (the scaffold-command dividing line) is a *construction* rule — it assumes the spec is in-tree, which for an adopter it is not).
>
> **Greenfield is brownfield with a seed commit.** A brand-new project started *with* the shipped tool is not a separate init path: check in the adopter baseline first — the user/company `.gitignore` (carrying the `.claude/*` command-surface allowlist per the gitignore ruling in `tooling.md` §4.5), plus whatever license/README stub — and the instant that commit exists there is a tree and a history to land *alongside*, which is exactly this document's precondition. So the four apparent scenarios collapse to two contracts: self-adoption (above), and adopter-init in three degrees of fullness — **re-init** (degenerate: everything present, near-nop), **greenfield** (near-empty: one seed commit), **brownfield-proper** (a real inherited codebase). All three are the same idempotent, never-clobber verb; they differ only in how much is already there for it to fill around.

The principle here is older than the current vocabulary (it predates the removal of the "contract" concept), but the principle itself is sound and survives the translation intact. Where the original spoke of "contracts," read **spec + tests-as-knowledge** (`sdlc.md` §5): a *spec* is the written intent, a *test proves a claim*. Inherited code has neither — it has tests that pass, but no one wrote down what they were *supposed* to mean.

---

## The principle: declared absence, not fabricated presence

An inherited codebase has tests but **no stated intent.** The cardinal rule:

> **Never reverse-engineer intent onto existing code.**

Inferring "what this code must have been meant to do" and writing it down as if it were authored intent **manufactures decisions that were never made.** It fabricates a history. Far better to *declare the absence* — "no intent exists here yet, and that's the honest state" — than to fake its presence. Declared absence is recoverable and true; fabricated presence is a lie that compounds.

This is the same instinct as the rest of the method: continuity is a thin byproduct of *real* decisions (`sdlc.md` §9), and you don't write down a decision that wasn't made. Brownfield just applies it to a repo full of code whose decisions are lost.

---

## Bootstrap (the brownfield profile)

**This is the `add-to-project` inbound flow** (`runner.md` §7): a real existing repo arrives in `source` with the spec docs alongside it, and the first spiral is *adoption*, not greenfield bootstrap. (The other inbound flows: `greenfield` — blank+docs, first spiral is Step-0 bootstrap; `install` — the image build, orthogonal.) The runner projects the repo in read-only and the agent adopts on a working copy; nothing authoritative is touched until a verdict claims it.

When adopting into an existing repo, after the operating-doc/skill layer is materialized (`tooling.md` §7 step 0):

1. **Write `vision.md` with `status: inferred`.** The project may need a vision to orient the loop — but mark it *inferred*, acknowledging it's reconstructed, not original. The status field is the honesty marker: a future reader knows this vision was assembled after the fact, not authored up front.
2. **Create the empty intent area.** No specs exist yet. An empty `specs/` (or equivalent) directory *is the truth* — don't seed it with fabricated specs.
3. **Initialize the spine state** (`.grade/state.json` — the layout is `tooling §4.5`) with the initial schema, exactly as clean-room does — `grade init` is **idempotent and never-clobbers**: a partial re-run fills only gaps, never overwriting a populated file (it lands *alongside* the existing tree, not over it).
4. **Classify the inherited tests** (below). This is the step unique to brownfield.

The repo's own git history is preserved; GRAD+E's gitflow shape (`tooling.md` §4.3) is established over it — `main`/`development` from wherever the repo currently sits, spirals branch from `development` as normal.

> **Outbound note (the harder, still-open case):** when the adopted project is itself a *living system you keep evolving elsewhere* (e.g. contributing a feature back into an actively-developed external app — the ecosystem case, `roadmap`), the target may have **moved while the spiral ran**, so claiming is *reconcile-onto-living-upstream*, not a clean merge. That `contribution-to-a-living-system` outbound mode is genuinely new and unresolved — see `runner.md` §7. Plain `add-to-project` (the repo is the authoritative home) does **not** hit this; it's the contribute-back case that does.

---

## Classifying inherited tests

Inherited tests are a gift — a **regression floor for free** — but they are *not* GRAD+E knowledge, because no one authored the claim behind them. They get two classifications by their state on arrival:

### p2p-unverified
**Inherited tests that are green on arrival.** They guard against regression, so they are real value — but they are **not** proven claims in the GRAD+E sense, because no one wrote the intent they were meant to express. The method's "every test proves a stated claim" expectation is **suppressed** for these, *because the absence is declared, not hidden.* They sit in the suite as a regression floor and ask nothing of you until you touch them.

### p2p-quarantined
**Inherited tests that are red on arrival** — already failing in the codebase you adopted. These **cannot block** anything: they were never green under GRAD+E, so they can't gate an Act-exit. They are **logged as risks** (in the findings/risk record), not silently deleted (deleting them hides a known problem) and not treated as a floor (they were never a floor). The baseline invariant shifts accordingly: from *"all tests green"* to **"the adopted baseline stays green"** — you don't regress what was passing, and the pre-existing failures are tracked, not owned.

---

## Intent on contact, never speculatively

The core adoption rule, and the thing that keeps brownfield from becoming a giant up-front documentation chore:

> **Author spec + tests-as-knowledge only for the code a spiral actually touches.** Never speculatively.

Concretely:
- **Touching an inherited test forces it into intent at that moment.** *If you modify it, you own it* — write the spec (the behavioral claim, its stated meaning) before you change the test. The act of changing it is the act of adopting it.
- **Untouched inherited tests stay `p2p-unverified` indefinitely.** They guard against regression without ever claiming intent. A file you never open never needs a spec. That's not debt — it's correctly-declared absence.

The codebase **earns its intent one collision at a time.** A spiral's footprint is the only thing that gets specced; everything outside the footprint remains an honest regression floor. Over many spirals, the parts of the codebase that actually change accumulate real intent, and the dormant parts stay exactly as inherited — which is the truth of how the project is actually being worked.

---

## Why this matters (the deep why)

Two failure modes this avoids, both worse than declared absence:

- **Big-bang documentation.** Adopting by writing specs for the *whole* inherited codebase up front is enormous, mostly wasted (most code won't be touched soon), and — worse — it's all *inferred*, so you've manufactured a mountain of fake intent. Intent-on-contact spends that effort only where it's real.
- **Silent fabrication.** Writing an inferred spec *without marking it inferred* erases the distinction between "decided" and "guessed." A year later no one can tell which intent is real. The `status: inferred` marker and the p2p-unverified classification keep that line bright.

Declared absence costs almost nothing and stays true. That's the whole bet: **an honest "we don't know yet" beats a convenient fiction, every time.**
