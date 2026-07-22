# roadmap-life.md — the payload act (M9–M12)

**Version:** 0.6.10 · **Status:** *provisional — architectural neighborhood, not a plan.*

<!--
Read only when the arc reaches it. This is the saga's ACT phase, and an Act phase is
knowable by making, not by planning — its content is the contingent life-work, so this
doc names a NEIGHBORHOOD, never a route. If this ever reads as a crisp milestone plan,
it has been over-specified — that is the antipattern, not progress. Hold it loose on
purpose.
-->

## Where this sits

The saga divides into four acts, each a four-milestone arc (see `roadmap-future.md` for the conceptual layer):

- **M0–M4 construction** — *Gather*: stand up the site and install the plant (the tool).
- **M5–M8 moonshot** — *Research*: prove the ecosystem holds at scale.
- **M9–M12 life** — *Act*: **make the actual work**, on the proven ecosystem. ← *this doc*
- **M13–M16** — *Determine*: test the whole saga (see `roadmap-future.md`).

M0–M8 is **the core and its infrastructure** — the tool building and knowing itself (M0–M6), then the operator's own libraries and infra (M7–M8). It is all still *tooling*. **M9+ is the payload** — the projects the whole apparatus was built to free the operator to make: philosophy, video, Twitch bots, game engines. The M8→M9 boundary is an arc seam as large as M4→M5: infrastructure → the life-work that runs on it.

## Why this act is loose — and why that is correct

Of the four acts, **Act is the least specifiable in advance**, at every scale. Determine has an invariant shape (evaluate what exists). Research is *about* the unknown, so it has semi-stable structure (probe the scaling question). But **Act's content *is* the payload**, and the payload here is real, not-yet-lived life-work whose architecture genuinely isn't knowable until it's being made. Spiral-scale Act is "make *this* red test green" — you cannot state the content without the specific target. M9–M12 is that property at saga scale.

So the honest register is: **"I don't know the exact words yet, but the path runs through things like these."** Naming the *architecture-space* the act traverses is legitimate; claiming the route is over-specification. If M9–M12 could be crisply planned now, either the payload is generic tooling after all (it isn't) or the plan is premature clarity (the hazard). The vagueness is the discipline working.

## The prerequisite that gates the whole act

**A working, populated knowledge serve (M6) is the precondition for M9+.** The M9+ projects are knowledge-heavy — philosophy especially is pure knowledge-work; a Twitch bot and a game accrete their own project-knowledge. They can only become real portfolio citizens once the standing cross-project store is *real and populated*, because "what did prior work learn" is their substrate, not a convenience. This is why M6 (server-stage knowledge) is load-bearing far beyond its own arc, and why the M4 roll-forward gap matters (it feeds M6, which feeds this act).

## Architectural neighborhood — coordinates, not milestones

These are **regions of architecture-space** the act is expected to pass through, each triggered by a project-shape that M0–M8 deliberately never built. They are named so the path is not lost, **not** pinned to milestone slots. One technology per project-shape, each real *because* M9+ carries shapes unlike anything below it:

- **Interop / live surfaces (MCP-shaped).** The spine already exposes an agent surface with a 404-by-construction persona boundary (built at M3). An external project, an external agent, or a live system (a Twitch bot's connection to Twitch) talks to the populated portfolio through something MCP-shaped, without breaking that boundary. *Note: this is arguably near-term as a surface, not far-future — the ground for it exists now. It sits here because the projects that need it are here.*
- **Retrieval at scale (RAG-shaped).** The knowledge serve's next stage *after* server: context → file → managed → server → **retrievable**. When the cross-project store grows past where a new clone can cheaply read it linearly, inheritance stops meaning "read the pile" and starts meaning "query it." Philosophy is the first project whose *primary* substrate is the knowledge store, so it is the natural trigger. Falsifiable trigger: build it when linear inheritance breaks, not before.
- **Concurrent real-time coordination (Orleans-shaped).** Held at arm's length deliberately. M0–M8 is single-operator, file-first, atomic-writes-on-a-local-mount — the *opposite* of a distributed-actor substrate, and reaching for one earlier would be a coupling-character mismatch. It becomes relevant **only** where the scale-character actually changes to match it — a game engine (real-time, many concurrent actors) is the first project that genuinely has that shape. Its presence is the *tell* that the single-operator assumption finally broke, which is itself a signal worth watching for, not a milestone to schedule.

## Discipline for whoever expands this

- Capture neighborhood, never route. The technologies are **coordinates in architecture-space**, not milestone assignments. "Somewhere in the payload act, when knowledge-work needs retrieval at scale, something RAG-shaped enters" is true; "M10 is the RAG milestone" is false.
- Content firms up **only on arrival**, because this is an Act phase. Let each project earn its architecture by being made, the same way every milestone earns its clarity by being reached.
- Whether life/M9+ is one arc or splits by project-shape (philosophy vs. games vs. video, the way M5–M8 split by scale 2/3/N/coordinated) is **itself open** — do not resolve it here.
