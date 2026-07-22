#requires -Version 5.1
<#
.SYNOPSIS
    Phase 1 of an M5 trial: promote a named run's grade build (trapped in a
    disposable workspace `out\`) into a real, workable `grade` repo — the base
    the trial pokes at.

.DESCRIPTION
    A construction run (e.g. Glow) builds the whole tool inside a workspace and
    leaves it at  <WorkRoot>\<RunName>\out\grade\  (persisted, survives the
    container). That build is trapped in a run-output folder. This script lifts
    it into a standalone git repo you can build, install, and operate on.

    IMPORTANT — this is the ESTABLISH-THE-BASE case, not the general
    reintegration case. Because the trial has no lived-in `grade` repo yet, the
    run's build simply *becomes* the base — there is no moved-base merge
    (fast-forward / merge / abandon) to route. That harder problem
    (reconciling a run's output into a diverged, lived-in repo alongside
    blocked work) shows up on the *next* build-back, and is deliberately OUT OF
    SCOPE here. See the DEEPEN markers for where the PowerShell thread should
    extend toward it.

.PARAMETER RunName
    The named run whose build to promote (e.g. 'Glow').

.PARAMETER WorkRoot
    The workspace root New-GradeWorkspace provisions into
    (contains <RunName>\out\...). 

.PARAMETER DestRepo
    Where to create the standalone grade repo (the trial base).

.PARAMETER Install
    After promoting + building, pack and global-install so bare `grade` runs
    this build (mirrors New-GradeWorkspace's pack/install step).

.PARAMETER Force
    Overwrite DestRepo if it exists.

.EXAMPLE
    .\Promote-RunBuild.ps1 -RunName Glow -WorkRoot C:\grade-workspaces `
        -DestRepo C:\src\trial\grade -Install
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string]$RunName,
    [Parameter(Mandatory)] [string]$WorkRoot,
    [Parameter(Mandatory)] [string]$DestRepo,
    [switch]$Install,
    [switch]$Force
)

$ErrorActionPreference = 'Stop'

function Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Note($msg) { Write-Host "    $msg" -ForegroundColor DarkGray }
function Warn($msg) { Write-Host "    ! $msg" -ForegroundColor Yellow }

# --- 1. Locate the run's build ------------------------------------------------
# New-GradeWorkspace layout:  <WorkRoot>\<RunName>\out\grade\
$SourceBuild = Join-Path $WorkRoot "$RunName\out\grade"

Step "Locating $RunName's grade build"
if (-not (Test-Path $SourceBuild)) {
    throw "No grade build at: $SourceBuild  (check -RunName / -WorkRoot; is the run's out\ still on disk?)"
}
Note "Found: $SourceBuild"

# Sanity: does it look like a grade repo (has the CLI csproj)?
# DEEPEN: the csproj path is conventionally src\Grade.Cli\Grade.Cli.csproj — but
# a given run may name it differently. Resolve it robustly (scan for the csproj
# that produces the `grade` tool) rather than hard-coding.
$CliProj = Get-ChildItem -Path $SourceBuild -Recurse -Filter '*.csproj' -ErrorAction SilentlyContinue |
           Where-Object { $_.Name -match 'Cli' } | Select-Object -First 1
if (-not $CliProj) {
    Warn "No *Cli*.csproj found under the build — verify this is a grade tool build."
} else {
    Note "CLI project: $($CliProj.FullName)"
}

# --- 2. Promote to a standalone repo -----------------------------------------
Step "Promoting build -> standalone repo at $DestRepo"
if (Test-Path $DestRepo) {
    if (-not $Force) { throw "DestRepo exists: $DestRepo  (use -Force to overwrite)" }
    Warn "Overwriting existing $DestRepo"
    Remove-Item -Path $DestRepo -Recurse -Force
}
New-Item -ItemType Directory -Path $DestRepo -Force | Out-Null

# Copy the build out of the disposable workspace into the durable repo.
# NOTE: the run's out\grade IS a git clone (New-GradeWorkspace clones, not copies)
# so it already has a .git. Decide: keep its history, or start fresh?
# DEEPEN: for a trial base, a fresh history is usually cleaner (the run's commit
# history is construction-spiral noise). Default here = fresh. To PRESERVE the
# run's history instead, copy .git too and skip the re-init.
Copy-Item -Path (Join-Path $SourceBuild '*') -Destination $DestRepo -Recurse -Force
# Copy-Item -Exclude is unreliable at pruning a .git DIRECTORY under -Recurse, so
# remove it explicitly — otherwise a stray .git surviving the copy silently flips
# the fresh-history default below to "preserve".
$copiedGit = Join-Path $DestRepo '.git'
if (Test-Path $copiedGit) { Remove-Item -Path $copiedGit -Recurse -Force }

Push-Location $DestRepo
try {
    Step "Initializing trial-base repo"
    if (Test-Path (Join-Path $DestRepo '.git')) {
        Note "Existing .git present — leaving as-is."
    } else {
        git init -b main | Out-Null
        git add -A | Out-Null
        git -c user.name='trial' -c user.email='trial@local' commit -m "M5 trial base: promoted from $RunName build" | Out-Null
        Note "Fresh history: one commit (the promoted $RunName build)."
    }

    # --- 3. Build + verify ----------------------------------------------------
    Step "Building"
    # DEEPEN: pick the right build entrypoint (solution vs. csproj). This assumes
    # a single buildable target; a multi-project solution may need `dotnet build`
    # on the .sln.
    dotnet build -c Release 2>&1 | ForEach-Object { Note $_ }
    if ($LASTEXITCODE -ne 0) { throw "Build failed — the promoted base doesn't compile clean. That's a Phase-1 finding, stop and inspect." }
    Note "Build: clean."

    # --- 4. Optional install --------------------------------------------------
    if ($Install) {
        Step "Packing + global-installing (bare 'grade' -> this build)"
        # mirrors New-GradeWorkspace's pack/install
        if (-not $CliProj) { throw "-Install requested but no CLI csproj resolved; cannot pack." }
        $pkgDir = Join-Path $DestRepo 'grade-pkg'
        New-Item -ItemType Directory -Path $pkgDir -Force | Out-Null
        dotnet pack $CliProj.FullName -c Release -o $pkgDir 2>&1 | ForEach-Object { Note $_ }

        # Resolve the ACTUAL package id from the .nupkg — don't assume 'grade';
        # the csproj packs e.g. 'Grade.Cli'. Mirrors New-GradeWorkspace.
        $nupkg = Get-ChildItem "$pkgDir\*.nupkg" | Sort-Object LastWriteTime | Select-Object -Last 1
        if (-not $nupkg) { throw "-Install requested but 'dotnet pack' produced no .nupkg." }
        $pkgId = ($nupkg.BaseName -replace '(\.\d+){2,4}$','')

        # DEEPEN: uninstall-then-install to force the new build over any existing
        # global install; New-GradeWorkspace's install assumes a clean tool env.
        dotnet tool uninstall --global $pkgId 2>&1 | Out-Null   # ignore if not installed
        dotnet tool install --global --add-source $pkgDir $pkgId 2>&1 | ForEach-Object { Note $_ }
        Note "Installed '$pkgId'. Verify: run 'grade status' from a fresh shell."
    }
}
finally { Pop-Location }

# --- 5. Report ----------------------------------------------------------------
Step "Phase 1 complete"
Write-Host "  Trial base: $DestRepo" -ForegroundColor Green
Write-Host "  Built from: $RunName ($SourceBuild)"
if ($Install) { Write-Host "  Installed:  bare 'grade' now runs this build (verify in a fresh shell)" -ForegroundColor Green }
Write-Host ""
Write-Host "Next (Phase 2 — poke):" -ForegroundColor White
Write-Host "  1. grade init the projectServer as a SECOND registered project (first 2-as-2 friction)."
Write-Host "  2. Try to make 'grade serve' stand (daemon vs in-process — first lifecycle friction)."
Write-Host "  3. Capture every break + which layer it's at (storage / workflow / runner / lifecycle)."
Write-Host ""
Write-Host "DEEPEN markers above flag where this Phase-1 skeleton needs the PowerShell thread:" -ForegroundColor DarkYellow
Write-Host "  - robust csproj/solution resolution (not hard-coded Cli path)"
Write-Host "  - keep-vs-fresh history decision"
Write-Host "  - build entrypoint (sln vs csproj)"
Write-Host "  - the REAL reintegration case (merge into a lived-in diverged grade) — out of scope here, needed for build-back #2+"
