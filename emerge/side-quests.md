# GRAD+E — Side quests

**Version:** 0.6.10 · the deferred / beyond-present-human register

**What a side quest is.** A capability the core method and tool do **not** require to work — deferred, often personal, and generally *beyond-present-human* (it matters once something others could touch, or once a machine acts without a human present). The maturation model brings this whole cluster onto the main line at **0.9 beta** (`roadmap`); before then, present-developer trust and file-first floors are enough. Nothing here blocks the core: remove every side quest and one developer with many projects still runs the method end to end.

This file is the **register** — for each side quest: what it is, why it's deferred, when it lands, and where it's specced. Most are homed in their layer's doc and only *pointed at* here. The **native desktop client** is the exception: it has no other home, so its content lives here in full, and the core docs refer to it generically ("a native desktop client") and point back.

---

## The native desktop client (WPF) — *homed here*

**What it is.** A native desktop application (currently WPF) that is a **direct-file client** of the off-git store — the CLI's GUI sibling. It reaches the file-first store directly, no server required, fully offline. In the Flux ecosystem it becomes the docked-bar surface (see `../enhance/roadmap-moonshot.md` — the Knight client family); this file needs none of those names, only "the native desktop client."

**Its one load-bearing role in the core docs.** It is the second *direct-file client* alongside the CLI — which is what makes the multi-client forcing function real: because more than one client reads the same store (CLI and native client direct; the SPA server-mediated), **no logic may live in a client** — behavior lives in the store's shape and the BFF. The core docs need only that generic role; the specifics below stay here.

**Specifics.**
- The current standalone widget keeps an `%appdata%` store; adopting the file-first store **demotes that from system-of-record to a local cache.**
- It can adopt the off-git store today (file-first floor is enough).
- **Proof ceiling (honest):** a container builds WPF only to *"compiles + contract-tests"* — Linux can't build it, Windows builds but can't display it — so the final *"it actually works"* proof lives **outside the container, on a real desktop.** That's the present-developer-on-own-machine case the method is built around, and it's why the client's real verification can't be a cold-container run.

**When it lands.** Contract can land early (M3/M4) as a surface definition; the implementation is **M7** (the native client surfaces).

---

## The register (pointers — specced in their own layer)

- **Unforgeable gate-auth enforcement (the hard-trust membrane)** — grade-internal: the cryptographic gate-token that lets the spine distinguish a human CLI-fire from an agent one without trusting the leg or command string. *Why deferred:* present-developer trust holds until *loss of presence* (the runner, unattended bootstrap). *Lands:* before any unattended human-gate firing / 0.9 beta. *Home:* `tooling §2` (Hardening; the structural floor until then is the presence rule — the runner routes through `/agent`). **Grade-internal** — not a client-ecosystem concern.
- **Standing service / daemon** — `grade serve` as a long-running service rather than a present-developer foreground verb. *Why deferred:* the foreground verb covers the single-developer case. *Lands:* when multi-machine / team need is real. *Home:* `projectServer` (heavy tier).
- **Trust-beyond-present-human (unattended operation)** — the runner earning *unattended* operation through attended real use, not by waiting on an open question. *Lands:* 0.9 beta. *Home:* `runner.md` / `projectServer §7`.
- **Off-git store engine uplift (queryable store)** — whether the off-git store stays flat files or is uplifted to something queryable, and to what engine. *Why deferred:* file-first is the floor and is enough to start; don't pick an engine ahead of evidence. *Lands:* when a real reason (team, multi-machine, scale) and a project to test against exist (store-hardening is M4). *Home:* `projectServer`.
- **Live credentials in unattended clones** — the subscription env-token (`CLAUDE_CODE_OAUTH_TOKEN` via the provisioners' `.env`) lets a clone act as the operator for as long as it runs. *Why deferred:* fine attended — the present human is the backstop (`tooling §2`, the presence rule); a year-long live credential in an *autonomous, unattended* clone is a different risk. *Lands:* must be revisited with the hard-trust membrane, before unattended operation / 0.9 beta. *Home:* the provisioners (`launch/RUNNING.md`); the trust question is `tooling §2`'s.

---

*The core method (`sdlc`), the tool (`tooling`, `agent-guide`), and the coordination layer (`projectServer`, `overview`) speak in generic terms — "a native desktop client," "hard-trust enforcement," "the queryable uplift." The specifics live here or in the named layer, so the core stands without the personal ecosystem.*
