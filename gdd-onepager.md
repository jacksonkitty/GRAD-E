# GDD — One Page

**What it is.** **GDD (GRAD+E-Driven Development)** is **GRAD+E specialized to software** — the general method (see the GRAD+E one-pager) with the software machinery filled in. Concretely: a lightweight development lifecycle for one developer with many projects that go dormant. The three fused ideas land as **Spiral** (riskiest unknown first), **Spec-driven** (work begins from short written intent), and **TDD** (a test proves a claim — the software form of GRAD+E's general "proof"). It runs with a notebook and git; tooling only *enforces* it, never decides it.

**Two objects, nothing between them.** A **spec** (what you want) and **tests** (what proves you have it). *Testing builds knowledge; a test proves a claim* — performance, stress, and security claims included.

---

## The shape — funnel → loop → seam

**The funnel** *(human — turns mess into work)*
- **Gather** — capture everything into an always-open buffer: ideas, bugs, half-thoughts.
- **Groom** — shape one item into a loopable **anchor**, name its type, decide it's worth a spiral (sizing optional). Owns *all* spiral birth and triage. (The agent never creates or triages a spiral.)

**The loop** *(one spiral — fixed order, variable weight)* — this is the **G-R-A-D**:
- **G · open** — take the next groomed anchor; name the spiral type. *(Gated.)*
- **R · Research** — record the p2p baseline (the branch's fork point); do the riskiest unknown first; for build work, write the failing test (f2p), validated red.
- **A · Act** — make it green; refactor; verify no regression.
- **D · Determine** — the agent verifies *beyond* the f2p and **proposes**; the human renders the verdict.

**The seam** *(human, between cycles)*
- **+E · Evaluate** — does this still matter? Done before re-entering.

The pipeline is **fixed** (always G-R-A-D — that's what makes it an SDLC, not notes); the **fill varies** by spiral type. A phase can pass through near-empty, but never disappears.

---

## The verdict — distinguished by what happens to the work
- **Accept** — *seal it.* Merge to `development`; the f2p joins the permanent suite.
- **Park** — *set it down.* Leave the branch unmerged but kept, with a handoff note. Resumable.
- **Abandon** — *walk away.* The branch never merges; **findings survive** (off-git). Nothing to undo — the branch *was* the isolation.
- **Send back** — *not yet.* The one **non-terminal** verdict: the human returns the spiral to Act on the same branch (no git effect) for another pass, rather than ending it.

## Gates — a policy, not a fixed pair
Each seam is **machine** (auto-checked, inviolable — e.g. green + no regression) or **human** (judgment). The per-run policy is **always-ask**, **autonomous** (human gates deferred — still fired, still held, confirmed as a batch), or **soft** (flow, escalate when needed), plus one-shot overrides.
**The invariant:** a human sets the policy and fires the human gates; the agent may **escalate** (ask for *more* human) but never **de-escalate**. *A human may never declare red is green.* Machine gates hold even in autonomous mode.

## Spiral types — phase-profiles, open-ended
Task (full G-R-A-D) · Spike (Act ≈ empty) · Refactor (Research ≈ empty) · Migration · Bug-swarm. The work tells you its shape.

## Anchors — what a spiral opens from
A groomed task (the default) · a research spike · a work-item (a coarse, milestone-ish container for work spanning several spirals). Work-items are **optional** and **coarser than a spiral**, made only when warranted, at Groom's judgment. (ADRs/MDRs are **not** anchors — they're decision-record artifacts a spiral *emits* at Determine.)

---

## The rest, briefly
- **Git:** `main → development → spiral/<index>`. The branch is the isolation; the terminal verdict is merge / keep-unmerged / don't-merge (send-back has no git effect — it returns to Act on the branch). `development → main` is where released-product versioning lives.
- **Numbering:** a global spiral index (never resets — the permanent handle) + per-milestone counts (reset per milestone).
- **Continuity is a thin byproduct:** intent + tests + the *rare* decision worth recovering (an ADR). If you're writing notes faster than code, you've overdone it.
- **Brownfield:** adopt by *declared absence* — never fabricate intent onto inherited code; inherited tests are a regression floor; write intent only for what a spiral actually touches.
- **Roles:** the human judges · the agent works · the tool enforces. Stay in lane.
- **The one rule above all:** *don't add mechanism ahead of evidence.*
