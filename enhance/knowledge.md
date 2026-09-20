# GRAD+E — Knowledge (`knowledge`)

**Version:** 0.6.16 · the third project — the standing corpus, and the first layer that does not presuppose the method
**Part of:** the GRAD+E document set (see `overview.md`). Knowledge sits beside `projectServer` and `runner` as a shell the method can run without, but it is the odd one out: `projectServer` and `runner` are GRAD+E-bound — strip the method away and they have nothing to serve or orchestrate — while **this layer is concept-independent.** A standing, queryable corpus has value on its own terms; the method is *a* producer of its content, never a precondition for its existence.

**The test this document must pass:** *a consumer that has never heard of GRAD+E can read the corpus correctly.* That is not a nicety — it is the property that makes knowledge the first genuinely independent third project (`../enhance/roadmap-moonshot.md`, M6), and every design call below is checkable against it.

**What it is, in one line:** a **realm** is an island of knowledge; a realm holds flat, shaped **collections**; a collection holds **entries** — and the only wall in the system is **ratification**, the human act that moves an entry from an agent's pile into the corpus.

> **Honest status — unbuilt, and this document is the build target.** M4 shipped the **local floor**: `grade knowledge add`, file-first, on a persisted path, **submit-only** — no promote path, `ratified` structurally unreachable (`tooling §2`). Everything from §1 onward is **M6 design, written normative-but-provisional** in the same register `runner.md` was written in before M4 built it. Nothing here is a claim about your tree. Spots marked **⚠ provisional** are genuinely unsettled and are expected to be corrected by the run that builds them, not cargo-culted.

---

## 1. What's decided

**Three levels, and only three.** **Realm → collection → entry.** A realm is a domain with its own lifecycle; a collection is a flat, shaped set inside it; an entry is one item. There is no fourth level and no nesting — see §4 for why, and for the escape valve that makes nesting unnecessary.

**A realm is an island.** No data crosses between established realms. Realms are separated as **instances**, not as a field on a shared table — the boundary holds by construction rather than by a predicate, the same shape as M4's "no promote path" making self-promotion impossible rather than forbidden (`tooling §2`). *The justification is not isolation-as-security* (see the next ruling); it is clean addressing, and cheap archive / export / sunset — the capability M6 actually owes, and the one thing a dedicated knowledge volume would have bought had it not been correctly retired (`runner.md §2`).

**The realm boundary is organizational, not authority.** Realms group; they do not gate. Nothing about crossing a realm boundary is a permission event, and no per-realm access model is built at M6. *This is a decision, not an omission* — record it, because `personal` (§3) **sounds** like a trust posture and a later reader will otherwise implement access semantics the name implied.

> **Premature clarity is avoided where possible, and handled gracefully where it happened.** This is the principle the whole organization surface (§8) exists to serve, and it is the method's own thesis applied one level up: you cannot know your realm taxonomy on day one, any more than you can know a feature's final form before working on it (`../README.md`). The first realm filling up and later splitting is **not a failure mode to prevent** — it is how the taxonomy earns its clarity. Every operation in §8 exists because the system must tolerate its own earlier guesses.

**Project is a facet, not a partition.** A realm holds many projects' knowledge, and **the realm does not care about project at all.** Project survives as **provenance on the entry** — a fact *about* an item, not its address. Two consequences:

- **A feature dissolves.** "Cross-project inheritance" (`../enhance/roadmap-moonshot.md`, M6's headline) stops being a mechanism to build. If the realm is the unit, inheritance is *reading the realm*; the cross-project framing was always an artifact of project being the container.
- **The grooming seam is unharmed.** `projectServer ↔ knowledge` wants *what does this project know* — under a facet model that is a query over provenance, not a privileged path. Same answer, no special structure.

**Provenance must be carried, because location no longer implies it.** Today an entry is project X's because it sits in X's `.grade/local/`. Once capture can happen outside a project, location derives nothing. This lands directly on the **record shape M4 was required to write** ("built for local, structured for the server," `tooling §2`) and is the continuity debt this layer inherits (§11).

**Two halves, one substrate.** The corpus holds both **knowledge** (durable findings, agent-submitted, inherited) and **personal-data-manager** content (tasks, events, the operator's own material). This is a **conscious amendment, not drift** — it is pre-figured by the Flux section's statement that the knowledge store is *the foundation* of the personal-plus-house ecosystem, with **KnightOwl** owning the data (`../enhance/roadmap-moonshot.md`). The naming follows from that: **KnightOwl is the substrate; the knowledge serve is what M6 builds on it.**

> **The halves share substrate, not lifecycle — and that is what makes the bolt clean.** Knowledge: agent-submitted → inbox → human sort → ratified → inherited. PDM: human-authored → born ratified → *not* inherited. They share realms, addressing, storage and the registry (the cheap things); they share **none** of the gate machinery (the expensive thing). Anything that welds the two lifecycles together is a defect, however tidy it looks.

---

## 2. The load-bearing constraint — concept-independence, and what keeps it honest

The corpus must be readable by a consumer that does not know the method. That constrains **where logic lives**, and two of the set's own precedents pull opposite ways: the runner's client is *deliberately* dumb while the **store computes the ranking** (`projectServer §5`) — logic belongs in the store; and M6 requires the interface not presuppose the method — method logic does not. Both hold once "logic" is split:

- **Corpus mechanics — in this layer.** Realms, collections, addressing and resolution, lineage, tombstones, query and retrieval, evict / fission / fusion, inheritability enforcement, near-duplicate detection. Method-neutral.
- **Method semantics — in `grade`.** The admission criterion, what *noise / finding / work* mean, routing "work" to the gather pool, which collections a clone hydrates for a given spiral, and the capture-on-dispel / inherit-on-spawn wiring (the **runner's** — only it sits at both ends of the clone lifecycle, `../enhance/flow.md`).

> **The heuristic, so this stays decidable later:** *does a consumer that has never heard of GRAD+E need this to read the corpus correctly?* **Yes** → this layer. **No** → `grade`.

Applied immediately to §6's resolution chain: *run* and *project* are grade nouns. So **this layer takes an ordered scope stack of opaque keys and resolves generically; `grade` supplies the names.** Mechanism in the layer, semantics in the caller — the pattern recurs, and it is the concrete form the heuristic takes.

**What keeps it honest is a second consumer, not discipline.** "No logic in a client" became structurally real only because a *second* direct-file client existed to break the moment logic leaked in (`side-quests.md`). The same trick applies here, and the **PDM half is that second consumer**: it does not know what a spiral is, so anything method-shaped that leaks into the layer breaks it visibly. *Write this down as the reason the PDM half is there*, or a later pass "cleans up" the bolt-on and removes the proof.

**Both failure modes, named.** **Too thin** — every consumer re-implements resolution, inheritability filtering and dedupe, and they drift; this is exactly what the project-mode flag's *one source, both derive* rule exists to prevent (`tooling §2`). **Too thick** — the layer presupposes the method and you have rebuilt `grade` inside the store, which is the cruft-audit's failure in a new home. **And a third, easier to miss: policy baked in as mechanism.** Staleness detection and merge proposals must be computed by something that can be switched off, never welded into the store — otherwise §9's anti-burial guarantees become unenforceable from outside.

---

## 3. Realms

- **Identity is an opaque id; the name is a label.** Renaming is therefore free and breaks no stored reference. This is load-bearing for §4 (addressing) and for §8 (a realm that outgrows its name after fission).
- **The registry is shared; contents are not.** For an agent to recommend a target realm (§8) it must know which realms exist. That is cross-realm *metadata*, not content, so the islands hold — but the line needs drawing explicitly. Realms register in **M5's Tier-1 registry**, alongside projects, which also makes *adding a realm is a registry entry, not a re-architecture* true — the same tell M5 is judged by.
- **Creation is deliberate, never automatic.** Under instance separation, creating a realm is provisioning, not `mkdir`, and identity established by accident is how you get sprawl. **One realm at init; every other is a human act** — the same authority shape as sorting. With fission available (§8) you never need to pre-create.
- **The init realm is named `personal`, and is not prompted for.** `default` is a **role** name and becomes a lie the moment a second realm exists; `personal` is a **domain** name and survives the split intact. It also teaches the right model on day one — realms are *about something*, not buckets. **Do not prompt for a name at init:** a naming demand at the moment of least clarity is the antipattern in miniature. Ship `personal`; rename is free.
- **Default-ness is a pointer, not a property of the realm.** Held in config (§6), aimed at whichever realm, movable. If default-ness were a property, you are back to the lie a rename was supposed to fix.

---

## 4. Addressing — `realm:collection`

The address form is **`personal:tasks`** — colon, not dot.

- **Why not a dot.** `personal.inbox` reads as DNS or a package path, and collides outright if realms are ever served as hosts. Dots also imply right-to-left hierarchy where this is left-to-right.
- **Why a colon specifically.** `prefix:localname` is **CURIE** syntax (`foaf:name`, `rdfs:subClassOf`). If the RDFS/OWL notch ever lands (`side-quests.md`), the address is *already* a CURIE and the realm registry is *already* the prefix map — the syntax chosen now does not fight the ontology later.
- **It also resists nesting.** `a.b.c` looks natural; `a:b:c` looks wrong. Given the two-level rule below, a separator that makes the illegal form look illegal is free enforcement.

**Two levels, flat.** Collections do not nest. Deep hierarchy is premature taxonomy one scale below the realm, and the escape valve already exists: **a realm with too many collections is a fission signal** (§8), not a prompt for sub-folders. Same mechanism, no new concept.

**Labels address; ids store.** The colon lives **only** in the human-facing surface — CLI, URL path, UI — and resolves through the registry to opaque ids. It never reaches disk or wire. *This is not cosmetic:* colons are illegal in Windows path components, and under instance separation realms will likely be directories. The obvious implementation — making the address string *be* the key — quietly welds name to identity and kills free rename. Keep the line hard.

**`inbox` is a reserved name** (§5), as is whatever the pending-refile set is called (§8). Reserving costs nothing now and a migration later.

**Collections are named by topic; shape is a property.** `personal:tasks` (shape: list), not `personal:tasklist`. Encoding shape in the name re-fuses the two axes §6 separates, and makes changing a collection's shape a rename of everything pointing at it.

---

## 5. The lifecycle — capture, sort, ratify

**The rungs**, continuing the information-flow ladder (`../enhance/flow.md`) rather than competing with it:

**local outbox** (agent-owned, in-workspace, on the persisted path — M4's store, reframed as an *outbox* rather than *the* store) → drained by the runner → **`realm:inbox`** (server-side, addressed, **not served**) → human sort → **`realm:collection`** (in the corpus).

**The one wall is ratification.** An entry in an inbox is *in* a realm's address space but outside its served set, so a consumer reading `personal` never receives the unsorted pile. Ratification is what moves an entry across.

> **Ratification is one human act carrying three payloads: disposition, shape, and realm.** The sort the set already specifies — *the human sorts and decides what each item is (noise / durable finding / work)* (`tooling §2`) — was always type-assignment; shapes and realms simply give the types somewhere to land. One surface, one gate, three obligations discharged. **Work** routes onward to the gather pool, whose primary consumer is Groom (§11 names the hole this exposes).

**The same-origin exception, and it is load-bearing.** A clone reads **its own lineage's outbox without a gate**. Ratification gates what crosses to *others*, not what a clone inherits from its own predecessors. Without this, inheritance hard-blocks on human throughput and the Meeseeks failure returns through a bureaucratic door — the precise failure `../enhance/flow.md` exists to prevent.

**Human-authored entries are born ratified, and never touch an inbox.** *Capture is not ratification* constrains **agents**; a human writing into a realm is ratifying by the act. So the web path writes direct to its collection. The mechanism that makes this safe already exists one project over: **projectServer's route-table persona boundary** — no gate-fire route under `/agent`, a 404 by construction (`projectServer §2`). Direct-to-realm writes sit on the human leg of that same split; do not re-derive an auth story here. *Keeping PDM entry out of the inbox is also what stops the sort queue mixing "is this a durable finding?" with "did I mean to add this task?" — different questions at different cadences (§9).*

**Show the target, never infer it silently.** Web entry takes its realm from the browse context (§6), which is correct — but a human working in one realm while capturing about another misfiles without noticing, and there is no move primitive to fix it with (§8). Display the destination at the point of entry. Same *make it readable rather than detectable* fix as the shelf-staleness stamp (`../enhance/flow.md`).

**Ratification living in this layer is the enforcement rung climbing, not a shuffle.** `tooling §2` is explicit that enforcement cannot exceed the rung its state sits on — `state.json` is a file the agent can write, so the actor-check sits at the same rung as the thing it protects, *and no signature repairs that* — and that **the rung climbs when authoritative state leaves the container.** A standing knowledge service is exactly that. Keep the split even here: **the layer owns the state and the transition** (submitted → ratified, actor-type required); **who counts as a human is configured**, not hardcoded.

---

## 6. Defaults — a resolution chain, not a value

"Default" is **the most specific pointer that exists**, resolved along a chain — the `git config` shape. Two chains on two axes, and conflating them will confuse later readers:

1. **Which realm** an entry lands in.
2. **Where inside it** — which collection an unplaced entry defaults to.

**The chain is `run → project → machine`**, and each tier is there because something actually sets it:

- **Run** — a clean-room reproducibility run (Prism, Lumina, Alpenglow) should not deposit into the same realm as the project it is verifying; verification knowledge is a different animal.
- **Project** — `.grade/config.json`.
- **Machine** — the Tier-1 registry.

**Team and organization tiers are named notches, not built ones.** They have no consumer: multi-user is explicitly a **side quest**, off the main ladder, and the method is built around *one developer, present, on their own machine* (`../README.md`). They place cleanly on the multi-user side-quest line — which is the line-audit passing, not the tiers being rejected. *Note the substitution:* the tier that actually exists above project is **machine**, because the registry is per-machine; `organization` is a tier for a boundary that does not exist yet.

**A tier earns its slot when something overrides at that level.** One that is always inherited and never set is dead weight that still must be resolved, documented and debugged.

**There is no inbox per tier.** `personal:inbox` is an address in a realm; *"my inbox"* and *"this project's inbox"* are **derived views over one unplaced set, filtered by provenance** — the same *derived-never-stored, no second truth to go stale* discipline as the portfolio view (`projectServer §8`). Four physical inboxes would be four stores that rot independently, and the set already carries that scar: *a third narrative store exists and is on no rung — name it or it strands*, which cost a three-minute cold read when it froze mid-M3 (`../enhance/flow.md`). It also runs straight into **one store, sorted — not two stores bridged** (`tooling §2`). *This holds until a real tenancy boundary exists; when one does, it is a genuine re-architecture driven by a real consumer, and that is fine.*

**Creation policy mostly dissolves under this model**, which is usually the sign the model is right: **defaults are pointers** (never created, only set — an unset pointer falls through the chain); **views are not created** (a view exists because a filter returns rows); **realms stay deliberate** (§3).

---

## 7. Shapes, and what may be inherited

**Do not enumerate the shapes.** The argument is already made for the ontology and applies verbatim one level up: *the shape should be discovered from what the corpus actually accumulated, not designed before it exists* (`side-quests.md`). Enumerating shapes now is the same speculative generality, earlier.

**Two shapes at M6, each with a live consumer.** The **log/pile** has one by construction — it is what M4 produces, so the roll-forward needs it. The second should be whichever form the **inheritance read** actually wants, answered by watching what a cold clone needs to come up oriented rather than by taste. ⚠ **provisional:** the guess is *list* (a clone wants "the gotchas in this area," not an essay); the run that builds this should check it against a real cold read and correct it. Everything else — record/table, snippet, reference, journal — is *a notch whose form is earned on arrival*, built when something reads it.

> **Inheritability is a per-collection property, and it is what makes the two-halves amendment safe.** The admission criterion — *would the next clone re-derive this painfully if it weren't written down; durable, non-obvious learnings, **not transient state*** (`tooling §2`) — applies to **knowledge collections**, not store-wide. A clone hydrating `personal` receives the findings collections and **not** the task list. Without this flag the PDM half quietly degrades every cold start, and the criterion erodes without anyone deciding it should.

---

## 8. Organization — evict, fission, fusion

**There is no move primitive.** An entry never travels from one established realm to another under its own power; that is the back door through which the island property dies.

**Evict carries a recommended realm, and it is not a move.** It decomposes into **demote + propose**: the entry drops out of the realm's served set into a pending-refile state carrying a *hint*, and re-enters a realm only through a human ratification — the same front door as everything else. This is `propose-never-decides` applied to the corpus, the same authority shape as Groom and as agent submission.

> ***Amended — `EvictedItem` returns, with the definition it lacked.*** The name is on the cruft-audit's kill list (`tooling §3`, `projectServer §1`): *an earlier build's dashboard noun — no method-level definition*, inherited uncritically. It is readmitted here **because it now has one** — a named state transition in the ratification lifecycle, with a named actor rule and a named consumer. *The reversal is recorded deliberately* so a later cold reader can tell the audit was revisited rather than forgotten. A spec document can carry a run's cruft forward; it can also re-earn a name it once cut.

**The load-bearing justification is staleness, not misfiling.** Misfiling is occasional. The structural case: **without eviction a realm is monotonic and rots**, and stale-but-plausible knowledge is the worst thing a corpus can hand a fresh clone — *present, resolvable, plausible, wrong*, the shelf liability one level up, and *absence is loud, staleness is not* (`../enhance/flow.md`). A store that is inherited-from on every spawn and never garbage-collected is a staleness generator pointed at every new clone.

**The agent is the right proposer**, because it is the heaviest **reader** — it hits the corpus at inherit-on-spawn and is best placed to notice *this contradicts what I just found* or *this belongs elsewhere*. Eviction-proposal is the reader's feedback channel back into the corpus; without it, reading and writing are disconnected and nothing self-corrects.

**Evicted is not deleted, and lineage survives** — capture date, origin, prior ratification. An operation that loses that is reporting a loss as tidiness, the knowledge-layer form of *no teardown reports a loss as kept* (`runner.md §1`). **Eviction reuses the sort, second pass:** discard (noise, terminal) or refile-with-recommendation. Not a new surface.

**Bulk reorganization is fission — a realm-level operation, not an item-level one.** Islands do not exchange inhabitants, but an island may **split into two islands**: realm A becomes A′ and B, independent from that instant, with no channel created. That is how "move on from the starting realm with no fuss" is satisfied without opening the door the first ruling closes. Its discipline:

- **The agent proposes the partition; the human approves the partition, not the entries.** Set granularity, one act — the same shape as the pre-authorization batch token (`projectServer §4`). Authority is unchanged; only granularity moves.
- **A partition need not be total.** Unclassified entries stay in the source. Without this the operation blocks on the long tail and nobody ever runs it.
- **The source realm survives**, possibly small. Fission subtracts; it does not consume.
- **Lineage records the split** — *came from realm A via fission at date D*.

**Fusion is permitted, and only because the boundary is organizational.** Structurally it is as safe as fission — a one-time terminal operation, no ongoing channel. Its hazard was *semantic*: merging realms that carried differing authority postures would have promoted one realm's content into the other's invisibly. §1's ruling removes that hazard. ⚠ **provisional:** fusion's collision semantics (duplicate addresses, conflicting collection names) are unspecified and should be settled by the run that builds it.

> **Reversibility is the real anti-burial mechanism.** The lineage rule adopted above for honesty turns out to be what makes review *fast*: burial is mostly caused by decisions feeling weighty, and if accepting a merge is undoable the human does not have to think hard. **Never ship an organize operation without its inverse — and say that is why**, or a later pass optimizes the lineage away as overhead and takes the review speed with it.

---

## 9. The proposal discipline — not burying the human

An agent that can propose is an agent that can flood, because proposing is cheap and reviewing is not. The set already solves this once for submissions (the admission criterion is flood control); organization proposals need their own, and every mechanism below has a precedent in the set:

1. **Organization runs on a trigger, never on agent initiative.** The agent does not get to notice that things are messy. The corpus becomes **expensive to inherit**, and *that* asks for a pass. Both the metric and the discipline exist: the cold read measured at three minutes (`roadmap.md`, orientation), and the falsifiable-trigger rule from the RAG notch — *build it when linear inheritance breaks, not before* (`../enhance/roadmap-life.md`). Ambient tidying proposals are how you get buried.
2. **At most one outstanding organization proposal per realm.** The runner's self-throttle verbatim — *at most one pending gate per project; the correct failure mode is idle, not runaway* (`projectServer §5`). The agent structurally cannot stack proposals.
3. **Declined sticks.** A declined proposal is tombstoned, or the same grouping returns next month and that *is* burial, just slower. Same discipline as evicted entries: the record of the decision survives the decision.
4. **Ignoring is free.** An unanswered proposal never blocks capture, ratification or inheritance. If the queue can gum up the wire, the human learns to fear it.
5. **Explicit defer is first-class — it is `park`, applied to a proposal.** GRAD+E already makes not-done states first-class and named (park, send-back, spike, block/resume, `sdlc §3`); this is the same move one layer out. **Defer carries a wake condition, not a date** — it re-enters when the trigger next fires. Dates make a queue that rots; conditions make one that is quiet until it is relevant. **And repeated deferral is evidence about the proposal, not about the human:** a second defer on the same grouping means the agent proposed the wrong shape and should stop proposing it, not wait for a third.
6. **Queue by review cost, not by type.** Merging two near-identical entries is a seconds-long look; repartitioning a realm is an afternoon. Sharing one queue and one cadence makes the cheap ones hide the expensive ones and the expensive ones make the cheap ones feel heavy. Cheap, high-confidence, intra-realm curation may flow continuously; taxonomic proposals are rare and triggered.

> **Why explicit defer must exist at all: silence teaches nothing.** Passive ignore and not-yet-seen are indistinguishable from the agent's side — the same argument that makes the M1 gate-probe a two-party act, where *an instantly-approved dialog and no dialog at all are indistinguishable from the tool-result side, so an agent that sees nothing has learned nothing* (`roadmap.md`, M1). Explicit defer converts the human's silence into a readable state.

---

## 10. Placement — M6, and what it inherits

**M6 is the milestone** (`../enhance/roadmap-moonshot.md`): the heavy knowledge store as the third project, *two → three, genuinely independent*. **M5 is the hard prerequisite** — it separates the substrate (2-as-2) and stands up Tier-1 storage, so M6 *adds* a third rather than *breaking* a coupling.

**The substrate climb completes here.** Stage 1 (ad-hoc file) → Stage 2 (managed `grade knowledge`, M4) → **Stage 3 (server)**, and *each stage ingests its predecessor* (`roadmap.md`, "knowledge climbs its substrate"). **The roll-forward is this milestone's own discipline:** every M4 local store lands in a realm, and because the mapping is many-to-one rather than per-store adjudication, *nothing is stranded* stays total.

**The roll-forward is nearly free under the shape model.** An M4 local pile is a **log-shaped collection**; ingest adjudicates nothing, provenance is preserved, and the *"built for local, structured for the server"* promise is kept by not needing to be kept.

**M6 also owns the promotion gate itself** — M4 shipped submit-only precisely so this would land with its first consumer, and the consumer is inheritance (`tooling §2`). The human sort surface (§5) and its actor-check are M6 work, not M4 debt.

**What M6 does not owe.** It does not build retrieval-at-scale (the RAG-shaped notch is the stage *after* server, triggered when linear inheritance breaks — `../enhance/roadmap-life.md`), and it does not build the ontology (`side-quests.md`). Both are later notches on this same line, and building either here is the speculative generality this layer is otherwise careful to avoid.

**Downstream, this milestone gates an arc.** *A working, populated knowledge serve is the precondition for M9+* (`../enhance/roadmap-life.md`) — the Life-arc projects are knowledge-heavy, and "what did prior work learn" is their substrate, not a convenience.

---

## 11. Open questions

- **The M4 record shape is still unspecified.** `tooling §2` requires a shape *ingestible by the server stage without transformation*, but no document states it — so the forward-compatibility promise has no referent to check against. Provenance (§1) is now a known required field; the rest is open. **This is the layer's principal inherited debt.**
- **The gather pool is still project-bound — the parallel hole.** Decoupling knowledge from project exposed it one rung over: *"fix the gutter"* has no project, so it has nowhere to go and the corpus absorbs it by default. Either the pool gets the same scoping treatment, or the corpus legitimately absorbs work-items under the two-halves amendment — but **decide, do not drift**. Settle before `household` exists.
- **Which second shape (§7)** — answered by observing a real cold read, not chosen.
- **The store engine.** `projectServer §8` leaves the off-git store's queryable uplift open and file-first as the floor; "queryable" is this layer's headline adjective, so the engine question arrives here for real. Note the interaction: instance separation means the choice is made *per realm*, which makes it cheaper to change than a single shared engine would.
- **Fusion collision semantics (§8)** — duplicate addresses and conflicting collection names on merge.
- **Where the roll-forward starts.** `roadmap.md` places the server stage *"M5-tail into M6"*; `../enhance/roadmap-moonshot.md` reads M6-owned throughout. Harmless today, but the two should be reconciled in one direction before M5 closes.
- **Agent-proposed eviction from a realm it is not currently reading** — resolved as a *relevance* question rather than a permission one (§1's organizational ruling), but the scoping policy is unwritten.

---

## Relationship to the rest of the set

`sdlc` defines why knowledge is the primary output at all. `tooling` owns the spine verb that captures it and the human gate that ratifies it. `projectServer` owns the surfaces this layer is *seen* through — the sort queue rides the pending-gate surface, and the persona boundary is reused rather than re-derived. `runner.md` owns the wiring at both ends of the clone lifecycle — capture-on-dispel and inherit-on-spawn — because only the runner sits at both. **This document owns the corpus itself: what a realm is, what may enter one, and what it takes to change one's mind later.**

And it owns the one property none of its neighbours have: **removing the method leaves this layer standing.** If a change to this document would break a consumer that never heard of GRAD+E, the change is wrong.
