# Running the tooling

GRAD+E ships **two provisioners**, and which one you want depends on a single question: **does `grade` exist yet?**

| | `New-Workspace.ps1` | `New-GradeWorkspace.ps1` |
|---|---|---|
| **For** | early milestones — the tool doesn't exist yet | the tool exists; you're using it |
| **Takes** | one `-Source` repo | a `-Manifest`: payload + tool-source + N work repos |
| **Gets the source in by** | **copying** the folder | **cloning** each repo (committed state only) |
| **grade** | the agent builds it from spec, inside | built from the manifest's `grade.source` and installed into the workspace |
| **Container** | the model | optional (`-Docker`); native otherwise |

They are not versions of each other. The bootstrap era has no tool to install, so the workspace is one repo and a shell. Once a tool exists, the workspace is a *composition* — the method it reads, the tool it runs, the projects it operates on — and that needs a manifest.

> **No public feed yet.** Both paths still build `grade` from source (see *The two gates* in the README). `dotnet tool install grade` from a feed is the distribution gate.

---

## The three scenarios

The first two are the **same build, at different points in the doc lifecycle** — same payload, different specs, because the payload moves between them.

**1 · Pioneer.** You're advancing `grade` against docs that don't yet describe what you're about to hit. The friction *is* the point: this is the run that discovers the gap. Source from your **working clone** — possibly ahead of origin, since you want the newest specs you have. Early in an arc this is `New-Workspace`; once a working tool exists to install, it's `New-GradeWorkspace` with grade as both the tool-source and a work repo.

**2 · Verifier.** You're building the same thing again, cold, against docs that *do* describe it — because the pioneer's friction got baked into `sdlc` and `tooling` in between. It should be easy, and easy *is the result*: it means the specs now carry what the pioneer paid for. Source from a **clean clone of what you pushed**, because the question this run answers is *did the published docs alone suffice?* Use `New-Workspace`: there's no tool to install, which is the point.

> **What changes between pioneer and verifier is the payload, not the run.** Same scenario, same mechanics, different spec version. The pioneer hits a gap; it lands in the docs; the verifier builds clean from spec alone. That loop is how these documents earn the claim that they reproduce.

**3 · Adopt — use GRAD+E on your own project.** You're not building `grade` — you're applying the method to your own work. This is `New-GradeWorkspace`, and it's **the normal case**: `payload` is the method docs, `repos` is your project, `grade` is the tool. For existing code the agent works from `brownfield.md` (adopt by declared absence, inherited tests as a regression floor, intent only on what a spiral touches).

**The payload/work split matters here.** In scenarios 1 and 2 the method docs and the work are the *same repo*, so "read the method" and "read the code" collapse. In scenario 3 they're different repos — the method lives in `payload`, your project lives in `repos` — and the agent must be told which is which. Nothing in the workspace enforces that binding; the kickoff carries it.

**What never travels.** The local evidence log (`findings.md`) and `deepNotes.md` are the **private layer** — they live in the overseeing thread where run experience is processed into doc changes. They are not in the repo, not in any workspace, and no run of any scenario sees them. There is no held-back material in a checkout to leak, which is why sourcing is about *which specs* a run gets, not *which contents*.

## Prerequisites

- **Fresh machine?** `scripts/Initialize-GradeHost.ps1` does the standing setup in one pass: creates `C:\src\repos` and `C:\work`, clones this repo (development branch), stages the provisioning scripts into `C:\work`, and walks the subscription-token setup below.
- **PowerShell** (Windows).
- **.NET** — required on the host for the native path; baked into the image for the container path.
- **Docker Desktop** — only if you're using `-Docker` (always, for `New-Workspace`) **and** the default engine. With **`-Engine wslc`** (Microsoft's WSL Containers, `wslc.exe`, WSL 2.9.3+ preview) the same containers run with no Docker Desktop at all — same Dockerfiles, mounts, and run-script verbs. Preview status: live-proof a throwaway workspace (restart via `start -ai`, `--env-file`, `:ro` mounts, and `New-GradeWorkspace`'s single-file entrypoint bind) before a real run.
- **Auth — either route; the scripts pick up whichever your host environment has:**
  - **Subscription (Pro/Max):** run `claude setup-token` once on the host (one browser approval; the token lasts about a year), set the printed token as `CLAUDE_CODE_OAUTH_TOKEN` in your user environment. Every workspace then starts authenticated — no per-workspace browser login.
  - **API key:** set `ANTHROPIC_API_KEY` (`sk-ant-…`), or fill in the placeholder the script writes to `.env`.
  - **Both set?** The API key takes precedence inside Claude Code — that run bills the API. The provisioner warns when it sees both.
  - **Auth failing in a fresh workspace after a long gap?** The token expired (they last a year) — re-run `claude setup-token`. The provisioner nudges when a token it has seen is nearing the horizon.
- For the container path, nothing else on the host — the base image carries .NET 8/9/10, Node 18/20/22, Python + uv, git, tmux, and the Claude Code CLI.

---

## `New-Workspace` — the bootstrap provisioner

```powershell
New-Workspace.ps1 -Source <per scenario> -Name <RunName> -Docker -RebuildImage -SkipArchive
```

Creates `C:\work\<RunName>\` with **`source/`** (a copy of `-Source`, mounted read-only), **`out/`** (the agent's work, persisted to the host — mounted in-container at `/workspace/<RunName>/`), **`remotehome/`** (the container's `/home/dev`, persisted across restarts), and — optionally — a folder you seed with prior captured knowledge. **There is no required knowledge volume:** `out/` is host-persisted and the store lives inside it, so the persisted-path contract is already met (`emerge/runner.md`). Seed a folder only when you want to hand a run material from outside; nothing needs one to survive teardown.. Builds `claude-dev-base` if missing, writes `.env` and `Run-<RunName>.ps1`, git-inits the source; with `-KickoffPrompt` it also prints the fill-in kickoff block (off by default).

**The flags.** `-Docker` builds/uses the container (omit to just stage folders). `-RebuildImage` forces an image rebuild — needed the first time, whenever the Dockerfile changes, and periodically on its own merits: the image bakes the Claude Code CLI (and, for `New-Workspace`, the entrypoint) at build time, so a stale image means stale auth/onboarding behavior. `-SkipArchive` leaves your other `C:\work\*` workspaces alone; **without it the script zips and then deletes them** into `C:\work\archive`. `-Ephemeral` adds `--rm` so the container self-deletes on exit (you can't restart it; `out/` still persists). `-DevContainer` swaps the hand-rolled Ubuntu base for the Microsoft devcontainers .NET image (container user `vscode` instead of `dev`; separate image name, so both flavors coexist — use `-u vscode` with `exec` there). `-KickoffPrompt` prints the fill-in kickoff block (off by default). `-Engine docker|wslc` picks the container engine (default `docker`; `wslc` is the WSL Containers preview — see prerequisites).

Start it (Terminal 1): `C:\work\<RunName>\Run-<RunName>.ps1`. You land as `dev` in **`/workspace/<RunName>/`** — the run directory, a writable copy; `/source` stays read-only. *(The run segment is in-container only: on the host `out\` is still the tree root, so promote and every host-side habit are unchanged.)*

---

## `New-GradeWorkspace` — the operating provisioner

```powershell
New-GradeWorkspace.ps1 -Name <RunName> -Manifest .\manifests\<run>.json -SkipArchive
```

The manifest is the run's composition:

```json
{
  "payload": { "source": "C:\\src\\repos\\GRAD-E", "ref": "main" },
  "grade":   { "source": "C:\\src\\repos\\grade", "ref": "main",
               "project": "src/Grade.Cli/Grade.Cli.csproj" },
  "repos": [
    { "name": "my-app", "source": "C:\\src\\repos\\my-app", "ref": "main",
      "pool": "pools/my-app-backlog.json" }
  ]
}
```

- **`payload`** — the method docs the agent reads. Defaults to the script's own repo; **set it explicitly** unless the script lives in your GRAD-E clone.
- **`grade`** — where the tool is built from. `project` is optional and is what triggers build+install; the tool lands in `<workspace>\grade-tool\` (isolated — it won't clobber a global `grade`). **Sourcing the tool at all is bootstrap-era scaffolding**: once there's a published feed, this block goes away and `grade` is simply installed.
- **`repos`** — the work targets, one clone each. `pool` is optional, relative to the manifest's directory.

Layout: `C:\work\<Name>\out\{payload, grade, repos\<name>}`. Each repo is an independent clone — no host-linked worktrees, no shared `.git`.

**The flags.** Same as above (`-DevContainer`, `-KickoffPrompt`, and `-Engine` included). Note `-Docker` is **opt-in** here: without it you get the folders provisioned and the tool installed, and you run natively.

**Invoking the tool.** The isolated install means bare `grade` isn't on PATH. Either add it for the session —
```powershell
$env:PATH = "C:\work\<Name>\grade-tool;$env:PATH"
```
— or call it by path. **An agent needs this too**: an agent that can't invoke `grade` can't advance the spine, and its work becomes invisible to the state machine no matter how good the work is.

---

## Filling the kickoff

With **`-KickoffPrompt`** (off by default), both scripts print the kickoff block with brackets (`{{…}}`) to fill. The provisioner auto-fills what it knows (run name, the method/work roots, and the derivable fields); the rest you complete:

| Placeholder | What goes there |
|---|---|
| `{{Run name}}` | the run's name (the provisioner fills this) |
| `{{method root}}` | where the method docs are — the agent reads them here |
| `{{work root}}` | where the agent builds |
| `{{tooling / projectServer / runner / brownfield}}` | the spec doc for the work — see the scenario table |
| `{{the milestone/spiral}}` | what to build, from the build sequence (`emerge/roadmap.md`) |
| `{{the boundary}}` | where to stop — the groomed edge it must not cross |
| `{{always-ask / autonomous}}` | the autonomy preset |
| `{{each milestone boundary / each open fork / each anchor-forming call}}` | when to pause and report |
| `{{materialize what the first step needs}}` | what to materialize before the first spiral |

> **For a single-root run** (Pioneer/Verifier — method and work are the same tree), say so and give the one path.

**The Roots block is the load-bearing part.** For `New-GradeWorkspace`, the method is `out/payload/docs/` and the work is `out/repos/<name>/` — different trees, and nothing enforces the binding but this prompt.

It reads the sources, reports its understanding, and **stops for your go before opening the first spiral** — that pause is the design.

**Starting the agent:** `claude`, or `claude --dangerously-skip-permissions` to run without per-action prompts.
> **The honest disclaimer.** `--dangerously-skip-permissions` removes Claude Code's action-by-action guardrails, and a container is *isolation, not a security boundary you should trust against hostile code.* For a sandbox you control, running a codebase building itself from your own spec, this is a reasonable convenience — but it's your call. The standard disclaimers about Claude Code, `--dangerously-skip-permissions`, and Docker-as-sandbox all apply. Do your own due diligence.

**(Optional) tmux + a second shell.** `tmux` (preinstalled) keeps a long run alive; a second shell into the same container is `docker exec -it -u dev claude-dev-<runname> /bin/bash -l`. Restart a stopped container with `docker start -ai claude-dev-<runname>`. The tmux config has mouse mode and `prefix + P` to save the scrollback to a file.

---

## What changes per scenario

| | Provisioner | Source points at | Kickoff `<SPEC>` |
|---|---|---|---|
| **1 · Pioneer** | either, by era | your **working clone** (newest specs, possibly unpushed) | `tooling` → `projectServer` → `runner`, as the arc reaches each shell |
| **2 · Verifier** | `New-Workspace` | a **clean clone of origin** (exactly what you published) | same as 1 — same build, cold, against the newer docs |
| **3 · Adopt** | `New-GradeWorkspace` | `payload` = method docs; `repos` = **your project** | `brownfield` (existing code) or the method docs alone (new) |

---

## Sourcing — pioneer vs. verifier

The only thing that differs is **which specs the run gets**:

- **Pioneer** sources from your **working clone**. You want the newest specs you have, including commits you haven't pushed.
- **Verifier** sources from a **clean clone of origin** — exactly what you published, nothing local:
```powershell
git clone <repo-url> C:\src\tmp\GRAD-E-clean
New-Workspace.ps1 -Source C:\src\tmp\GRAD-E-clean -Name <RunName> -Docker -SkipArchive
```
Sourcing the verifier from your working tree doesn't corrupt it with private material — there is none to leak — it just answers a weaker question: *did my local docs suffice?* rather than *did the published ones?*

**A note on the two provisioners' source semantics**, since they differ and it will bite you once: `New-Workspace` **copies** the folder (it does not honor `.gitignore` — whatever is physically there travels). `New-GradeWorkspace` **clones** the ref you name (only committed state travels — uncommitted work simply isn't there, and the clone comes up thin while reporting success). "Prepare a run" always includes "commit what you want it to see."

## Close-out — before a run workspace is discarded

1. **Claim `.grade/local/`** — the off-git store (Gather buffer, pool, handoffs, local knowledge) travels with nothing by design; an unclaimed teardown reports a loss as kept.
2. **The close-out interrogation is the operator's instrument and lives outside this set** — deliberately not described here.
3. **Operator-seat notes:** the portal binds loopback by default — reach it via your client's port-forward or a `docker exec` relay, never by asking the agent to rebind mid-run. The client registers scaffolded command files **at session start** — restart your client session after any run that scaffolds `.claude/commands/`, or the gate-command surface stays invisible.
4. **Ad-hoc spirals** (work done in chat-space, outside a workspace) get a **minimum viable spine**: an explicit open, an explicit verdict request at the boundary, one ledger line of state.
