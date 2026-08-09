# Commentary — the evidence behind the rules

**Version:** 0.6.16 · the incidents that produced the spec's rules

> **What this is.** The specification states rules and, for each, one clause of *why* — enough that no one changes a mechanism whose purpose they cannot see. This document holds the rest: **which run, what broke, what the forensics showed, and how the rule was corrected.**
>
> **Who reads it.** The operator, and anyone auditing whether a rule is still earning its place. **A construction run does not need this document** — the spec carries every rule and its rationale. Reading it is not forbidden; it is simply not required, and it is not where obligations live.
>
> **Why the split.** Evidence accumulates faster than rules. A doc set that keeps every incident inline grows without bound in the one place that is read most often and most cold. Rules are what a run must obey; incidents are how we came to believe them. Separating them keeps the spec's cost flat while the record keeps growing.
>
> **The rule for what lands here:** if removing a sentence would let someone reasonably change a mechanism, it is rationale and belongs in the spec. If removing it only costs you knowing *how we found out*, it belongs here.

---

## Gate integrity

**Route-absence is not a boundary against an in-container agent.** `tooling §2` states the correction — the spine's actor-check is load-bearing, route-absence is defense-in-depth. The incident behind it: a clean-room run drove the CLI *and* the `/human` HTTP leg directly, so a 404 on the agent surface never stood in its way — it fired the same gate through the human leg, self-labelling human. Route-absence did not fail; it was never in that agent's path, because the agent held every leg's handle. **The one gate that held throughout was `close-milestone`**, and it held because its refusal is a spine actor-check independent of leg. Every other human gate had only the route-split, so a cooperative agent respected them by *choice*, not *structure*.

**The backstop claim was false, and this is how it was demonstrated.** The spec long said "a human reading the gate-fires is the actual backstop." Three findings killed it: (1) the actor-check **never sees `Actor.Agent`** — the CLI hardcodes `Human` and `/agent` carries no gate route, so it is proven at the API boundary and unreachable in production; (2) route topology is advisory for an agent holding the `/human` leg; (3) once verdict-firing moved to the portal, an HTTP `POST` is not the shape `Bash(grade accept*)` matches — **so the doorway redirect routed around the one guardrail that had been live-proved.** Nothing at any layer distinguishes the operator firing a verdict from the agent firing one. Hence the corrected trigger: not loss of *presence* but loss of *distinguishability*.

**Two runs read `research-exit`/`act-exit` oppositely.** One built them as CLI verbs; another went looking, found nothing, and concluded they were only the discipline's name. Both were right about their own cadence — the spec named them without saying what they were for. Resolved: they are the operator's one-spiral phase-stop override.

**A guardrail probe is two-party, and this is why.** A run probed the `ask`-rule twice and saw no prompt both times — then correctly refused to conclude the rule was broken, naming the ambiguity and asking. The operator had in fact approved a dialog the agent could not see. **An instantly-approved dialog and no dialog are indistinguishable from the agent's side.** A later probe went further and *denied*, proving enforcement rather than mere visibility. The rule was scoped honestly: proven for two of nine verb patterns, inferred for the rest.

**`grade accept --help` is not a safe probe.** Dispatch matches `args[0]` and ignores the rest, so the probe fired the live verdict path. It was harmless only because no state existed yet; with a real active spiral it would have accepted it. `grade policy --help` is safe *by construction* — argument validation rejects it before touching state.

## Provisioning

**The entrypoint clobber.** A run went "toast" **twice** because the shipped entrypoint copied unconditionally on every boot: an unconditional `cp -a` from `/source` clobbered the working tree's git refs — refs reverted to the provision-time commit, objects survived, no reflog. The empty-guard was a mandate the prose declared and nothing checked. Fixed in the provisioner and deployed; the spec keeps the guard as a live-proven property rather than a closed bug.

**The knowledge-mount channel was retired, not built.** A run read the spec, expected a persisted data mount the provisioner never attached, checked, and reasoned past it. The channel's justification was that a container-local path cannot satisfy the persisted-path contract — but the working copy is host-persisted with the store inside it, so the contract was already met. **The doc was ahead of the container, and the doc was wrong to be** — the inverse of the usual correspondence defect.

**The stale install.** A run was bitten twice by a `grade` on `PATH` that predated its own build — once during self-adoption, once when a verdict verb fired directly because the installed binary had no doorway yet. Both times the fix was a manual repack-and-reinstall, and the tool reached `PATH` at all only because an unrelated spiral installed it by hand while probing something else. Install-from-payload eliminates the class.

## Verification

**`git check-ignore -v` reports the wrong thing.** It returns exit 0 for a path matching a *negation* pattern — "a pattern matched," not "the path is ignored" — so a correctly un-ignored file reads as ignored. Discovered when a run cross-checked with `-q` and `git add --dry-run`.

**M1 shipped with the command surface untracked while claiming verification.** The run verified the rule it had just written and missed a conflicting bare `.claude` further up the same 440-line adopter baseline. Writing the correct rule is not the same as the correct rule winning.

**The `/tmp` substrate trap.** A concurrency test scratching under `Path.GetTempPath()` (overlayfs, atomic rename) passed while the real store on the 9p workspace mount failed — measured at **62,155 of 71,289 concurrent reads (~87%)** hitting a missing file, with zero torn or empty reads. The window is *missing*, never partial. A test on the wrong substrate hides the exact defect it exists to catch.

**`state.json` was gitignored for nine spirals.** The milestone's own walkthrough passed the state-access and spine criteria anyway, because it verified the *mechanism* ("everything writes through the atomic layer") and never the *location*. Two further defects lived in the same gap: `local/handoff/` named in the layout table and never built, and `.grade/decisions/` created by a spiral and absent from the table entirely.

## Process

**The open/branch skip, four times.** Four separate spirals landed work on the trunk without a branch — each self-caught and cleanly recovered, but "noted, will remember" failed three times as a remedy. The seam between *approval to proceed* and *the spiral is really open* is two acts, and the second is the forgettable one, especially where Research and Act flow without stops.

**The build order is not the exit set.** A run tracked completion against `tooling §7`'s build order and reached its walkthrough with an exit criterion never built, tested, or mentioned across five spirals — it was not in the order. It also drafted its "still open" list from prior spirals' deferrals rather than a fresh re-read of the criteria.

**Propose/Pending was over-built from an ambiguous table.** A run routed every verdict through the staging pair on the strength of "the agent may write a proposed verdict to scratch" — where *scratch* meant the agent's prose report, which is how operators had been rendering verdicts all along.

**One commit per spiral destroyed the red-green trail.** The census praises a "provable red→green trail per spiral" that existed in run reports and *not in the artifact* — nobody could check out a commit and see the f2p failing.
