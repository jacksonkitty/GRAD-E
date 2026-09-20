# New-GradeWorkspace.ps1 — GRAD+E workspace provisioner
#
# Provisions a multi-repo workspace for grade: the method payload, the grade
# tool itself, and N target repos grade will operate on. Each repo is an
# independent git clone — no host-linked worktrees, no shared .git state.
#
# Manifest shape (JSON):
#
#   {
#     "payload": {
#       "source": "C:\\src\\Repos\\GRAD-E",   // method docs; defaults to this script's repo
#       "ref": "main"                          // optional
#     },
#     "grade": {
#       "source": "C:\\src\\Repos\\grade",
#       "ref": "main",
#       "project": "src/Grade.Cli/Grade.Cli.csproj"  // optional; triggers build+install
#     },
#     "repos": [
#       {
#         "name": "my-app",
#         "source": "C:\\src\\Repos\\my-app",  // local path or remote URL
#         "ref": "main",                        // optional
#         "pool": "pools/my-app-backlog.json"   // optional; relative to manifest dir
#       }
#     ]
#   }

param(
    [Parameter(Mandatory)]
    [string]$Name,

    [Parameter(Mandatory)]
    [string]$Manifest,

    [switch]$Docker,
    [switch]$RebuildImage,
    [switch]$SkipArchive,
    [switch]$Ephemeral,
    [switch]$DevContainer,
    [switch]$KickoffPrompt,
    [ValidateSet('docker','wslc')]
    [string]$Engine = 'docker'
)

$ErrorActionPreference = "Stop"

$WorkRoot      = "C:\work"
$ProjectDir    = "$WorkRoot\$Name"
$ArchiveDir    = "$WorkRoot\archive"
# Container flavor: classic hand-rolled Ubuntu base (user 'dev'), or -DevContainer —
# the Microsoft devcontainers .NET base (user 'vscode'). Separate image names, so
# both flavors coexist on the same host.
$ContainerUser = if ($DevContainer) { "vscode" } else { "dev" }
$ImageName     = if ($DevContainer) { "claude-devc-base" } else { "claude-dev-base" }
$ContainerName = "claude-dev-$($Name.ToLower())"
$ManifestDir   = Split-Path -Parent (Resolve-Path $Manifest)

# Container engine: docker (default) or wslc — Microsoft's WSL Containers
# (docker-compatible CLI, WSL 2.9.3+ preview; no Docker Desktop needed).
# Same Dockerfiles, mounts, and run-script verbs either way. The wslc path is
# UNPROVEN until a throwaway workspace passes the live punch list: restart
# (`start -ai`), `--env-file`, `:ro` Windows-path mounts, and — specific to
# THIS script — the single-file bind of entrypoint-grade.sh over /entrypoint.sh.
if ($Docker) {
    if (-not (Get-Command $Engine -ErrorAction SilentlyContinue)) {
        Write-Error "Container engine '$Engine' not found on PATH$(if ($Engine -eq 'wslc') { ' (wslc needs the WSL 2.9.3+ preview)' })."
        return
    }
    if ($Engine -eq 'wslc') {
        Write-Host "NOTE: -Engine wslc is preview — restart/mount semantics (incl. the single-file entrypoint bind) unproven here; live-proof a throwaway workspace first." -ForegroundColor Yellow
    }
}

$mf = Get-Content -Path $Manifest -Raw | ConvertFrom-Json

# Default payload = this script's repo root (the script lives in scripts\, one level down).
$PayloadSource = if ($mf.payload -and $mf.payload.source) { $mf.payload.source } else { Split-Path -Parent $PSScriptRoot }

# ============================================================
# Helpers
# ============================================================

function Invoke-CloneRepo {
    param(
        [string]$Label,
        [string]$Source,
        [string]$Dest,
        [string]$Ref
    )
    if (Test-Path "$Dest\.git") {
        Write-Host "  ${Label}: already present — skipping." -ForegroundColor DarkGray
        return $false
    }
    Write-Host "  ${Label}: cloning from $Source..." -ForegroundColor Cyan
    git clone --no-local $Source $Dest 2>&1 | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }
    if ($LASTEXITCODE -ne 0) {
        Write-Error "${Label}: clone failed."
        return $false
    }
    if ($Ref) {
        git -C $Dest checkout $Ref 2>&1 | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }
    }
    return $true
}

function Write-KickoffPrompt {
    param([string]$PayloadPath, [string]$RunName)
    $kickoffPath = Join-Path $PayloadPath "launch\kickoff-template.md"
    if (-not (Test-Path $kickoffPath)) {
        Write-Host "  (kickoff template not found at $kickoffPath)" -ForegroundColor DarkGray
        return
    }
    $kickoffTemplate = Get-Content -Path $kickoffPath -Raw
    $promptBlock = ($kickoffTemplate -split '(?m)^---\s*$')[1].Trim()

    # Fill what we can derive; the remaining {{...}} brackets are the human's to complete.
    # Manifest workspace: the method is the payload tree; the work root is derivable
    # only when the manifest names exactly one work repo.
    $methodRoot = if ($Docker) { "/workspace/$RunName/payload" } else { Join-Path $ProjectDir 'out\payload' }
    $promptBlock = $promptBlock `
        -replace '\{\{Run name\}\}',    $RunName `
        -replace '\{\{method root\}\}', $methodRoot
    if ($mf.repos -and @($mf.repos).Count -eq 1) {
        $workRoot = if ($Docker) { "/workspace/$RunName/repos/$($mf.repos[0].name)" } else { Join-Path $ProjectDir "out\repos\$($mf.repos[0].name)" }
        $promptBlock = $promptBlock -replace '\{\{work root\}\}', $workRoot
    }

    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Magenta
    Write-Host " KICKOFF PROMPT" -ForegroundColor Magenta
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Magenta
    Write-Host ""
    Write-Host $promptBlock -ForegroundColor White
    Write-Host ""
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Magenta
    Write-Host " Fill the remaining {{...}} brackets above, then paste into the run." -ForegroundColor DarkGray
    Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Magenta
}

# ============================================================
# PART 1: COMMON SETUP
# ============================================================

# --- Archive old workspaces ---

if (-not $SkipArchive) {
    $SkipNames = @("active", "archive", $Name)

    Write-Host "Archiving old workspaces..." -ForegroundColor Cyan

    if (-not (Test-Path $ArchiveDir)) {
        New-Item -ItemType Directory -Path $ArchiveDir -Force | Out-Null
    }

    $folders = Get-ChildItem -Path $WorkRoot -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -notin $SkipNames }

    foreach ($folder in $folders) {
        $zipName = "$($folder.Name).zip"
        $zipPath = Join-Path $ArchiveDir $zipName

        if (Test-Path $zipPath) {
            $timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
            $zipName = "$($folder.Name)-$timestamp.zip"
            $zipPath = Join-Path $ArchiveDir $zipName
        }

        Write-Host "  Archiving $($folder.Name) -> archive\$zipName" -ForegroundColor DarkGray
        # Never archive credentials — .env carries live tokens/keys.
        $staleEnv = Join-Path $folder.FullName ".env"
        if (Test-Path $staleEnv) { Remove-Item $staleEnv -Force }
        Compress-Archive -Path $folder.FullName -DestinationPath $zipPath -CompressionLevel Fastest
        Remove-Item -Path $folder.FullName -Recurse -Force -Confirm:$false
    }
}
else {
    Write-Host "Skipping archive step." -ForegroundColor DarkGray
}

# --- Create workspace directories ---

$isUpdate = Test-Path $ProjectDir
if ($isUpdate) {
    Write-Host "Workspace '$Name' exists — updating." -ForegroundColor Yellow
}
else {
    Write-Host "Creating workspace at $ProjectDir..." -ForegroundColor Cyan
}

New-Item -ItemType Directory -Path "$ProjectDir\out" -Force | Out-Null
New-Item -ItemType Directory -Path "$ProjectDir\out\repos" -Force | Out-Null
New-Item -ItemType Directory -Path "$ProjectDir\remotehome" -Force | Out-Null

# ============================================================
# PART 2: NON-DOCKER PATH
# ============================================================

if (-not $Docker) {
    Write-Host "Provisioning repos..." -ForegroundColor Cyan

    # Payload (GRAD-E method docs — cloned, read-only by convention)
    Invoke-CloneRepo -Label "payload" -Source $PayloadSource `
        -Dest "$ProjectDir\out\payload" -Ref ($mf.payload.ref) | Out-Null

    # Grade tool
    if ($mf.grade -and $mf.grade.source) {
        Invoke-CloneRepo -Label "grade" -Source $mf.grade.source `
            -Dest "$ProjectDir\out\grade" -Ref ($mf.grade.ref) | Out-Null

        $toolPath = "$ProjectDir\grade-tool"
        $alreadyInstalled = Test-Path (Join-Path $toolPath 'grade*')
        if ($mf.grade.project -and -not $alreadyInstalled) {
            $projPath = Join-Path "$ProjectDir\out\grade" $mf.grade.project
            if (Test-Path $projPath) {
                Write-Host "  grade: building and installing..." -ForegroundColor Cyan
                dotnet pack $projPath -c Release -o "$ProjectDir\grade-pkg" 2>&1 |
                    ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }

                # Resolve the ACTUAL package id from the .nupkg just produced
                # (don't assume it's 'grade' — the csproj packs 'Grade.Cli').
                $nupkg = Get-ChildItem "$ProjectDir\grade-pkg\*.nupkg" |
                         Sort-Object LastWriteTime | Select-Object -Last 1
                # Grade.Cli.0.6.7.nupkg -> package id = 'Grade.Cli'
                $pkgId = ($nupkg.BaseName -replace '(\.\d+){2,4}$','')

                # Per-workspace isolation: install under a tool-path unique to this
                # workspace so it never collides with a global 'grade'.
                dotnet tool install --tool-path "$toolPath" --add-source "$ProjectDir\grade-pkg" $pkgId 2>&1 |
                    ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }

                Write-Host "  grade: installed to $toolPath (isolated to this workspace)" -ForegroundColor Green
                Write-Host "  add to PATH for this workspace, or invoke as $toolPath\grade" -ForegroundColor DarkGray
            }
        }
        elseif ($alreadyInstalled) {
            Write-Host "  grade: already installed at $toolPath — skipping build." -ForegroundColor DarkGray
        }
    }

    # Target repos
    foreach ($repo in $mf.repos) {
        $repoDest = "$ProjectDir\out\repos\$($repo.name)"
        $cloned = Invoke-CloneRepo -Label $repo.name -Source $repo.source `
            -Dest $repoDest -Ref ($repo.ref)

        if ($cloned) {
            # --------------------------------------------------------
            # Post-clone hooks — uncomment when grade CLI verbs finalize.
            # Sequence: init → register → pool import
            # --------------------------------------------------------

            # grade init $repoDest
            # grade register $repoDest

            if ($repo.pool) {
                $poolFile = Join-Path $ManifestDir $repo.pool
                if (Test-Path $poolFile) {
                    # grade pool import --repo $repoDest $poolFile
                    Write-Host "  $($repo.name): pool file ready at $poolFile (import hook pending)" -ForegroundColor DarkGray
                }
            }
        }
    }

    if ($KickoffPrompt) { Write-KickoffPrompt -PayloadPath $PayloadSource -RunName $Name }

    Write-Host ""
    Write-Host "Done! Workspace '$Name' is ready (no container)." -ForegroundColor Green
    Write-Host ""
    Write-Host "  Workspace:  $ProjectDir\out" -ForegroundColor White
    Write-Host "  Payload:    $ProjectDir\out\payload" -ForegroundColor White
    if ($mf.grade) {
        Write-Host "  Grade:      $ProjectDir\out\grade" -ForegroundColor White
    }
    foreach ($repo in $mf.repos) {
        Write-Host "  Repo:       $ProjectDir\out\repos\$($repo.name)" -ForegroundColor White
    }
    Write-Host ""
    return
}

# ============================================================
# PART 3: DOCKER PATH
# ============================================================

# --- Populate shelf (bare clones for local sources; transport only) ---

Write-Host "Populating shelf..." -ForegroundColor Cyan

New-Item -ItemType Directory -Path "$ProjectDir\shelf" -Force | Out-Null
New-Item -ItemType Directory -Path "$ProjectDir\shelf\pools" -Force | Out-Null

function Add-ToShelf {
    param([string]$ShelfName, [string]$Source)
    $dest = "$ProjectDir\shelf\$ShelfName"
    if (Test-Path $dest) {
        Write-Host "  shelf\${ShelfName}: already present." -ForegroundColor DarkGray
        return
    }
    if ($Source -match '^https?://|^git@') {
        Write-Host "  shelf\${ShelfName}: remote — container will clone directly." -ForegroundColor DarkGray
        return
    }
    if (-not (Test-Path $Source)) {
        Write-Error "Source not found: $Source"
        return
    }
    Write-Host "  shelf\${ShelfName}: bare-cloning..." -ForegroundColor Cyan
    git clone --bare $Source $dest 2>&1 | ForEach-Object { Write-Host "    $_" -ForegroundColor DarkGray }
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed to bare-clone $Source"
    }
}

# Payload
Add-ToShelf -ShelfName "payload" -Source $PayloadSource

# Grade
if ($mf.grade -and $mf.grade.source) {
    Add-ToShelf -ShelfName "grade" -Source $mf.grade.source
}

# Target repos + pool files
foreach ($repo in $mf.repos) {
    Add-ToShelf -ShelfName $repo.name -Source $repo.source
    if ($repo.pool) {
        $poolSource = Join-Path $ManifestDir $repo.pool
        if (Test-Path $poolSource) {
            Copy-Item -Path $poolSource -Destination "$ProjectDir\shelf\pools\$(Split-Path $repo.pool -Leaf)" -Force
            Write-Host "  pools\$(Split-Path $repo.pool -Leaf): copied." -ForegroundColor DarkGray
        }
        else {
            Write-Host "  WARNING: Pool file not found: $poolSource" -ForegroundColor Yellow
        }
    }
}

# Copy manifest (container reads it at /mnt/manifest.json on each start)
Copy-Item -Path $Manifest -Destination "$ProjectDir\manifest.json" -Force

# --- Ensure base image ---

$imageExists = & $Engine images -q $ImageName 2>$null
$shouldBuild = (-not $imageExists) -or $RebuildImage

if ($shouldBuild) {

    $dockerfile = @'
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl wget git ca-certificates gnupg build-essential \
    sudo unzip tmux gosu libicu-dev locales \
    && rm -rf /var/lib/apt/lists/*

RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && locale-gen
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

RUN wget https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh \
    && chmod +x /tmp/dotnet-install.sh \
    && /tmp/dotnet-install.sh --channel 8.0 --install-dir /usr/share/dotnet \
    && /tmp/dotnet-install.sh --channel 9.0 --install-dir /usr/share/dotnet \
    && /tmp/dotnet-install.sh --channel 10.0 --install-dir /usr/share/dotnet \
    && ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet \
    && rm /tmp/dotnet-install.sh

ENV DOTNET_ROOT=/usr/share/dotnet
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-venv python3-pip \
    && ln -sf /usr/bin/python3 /usr/bin/python \
    && rm -rf /var/lib/apt/lists/*

RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:${PATH}"

ENV NVM_DIR=/usr/local/nvm
RUN mkdir -p ${NVM_DIR} \
    && curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash \
    && . ${NVM_DIR}/nvm.sh \
    && nvm install 18 \
    && nvm install 20 \
    && nvm install 22 \
    && nvm alias default 22 \
    && nvm cache clear

RUN echo 'export NVM_DIR="/usr/local/nvm"' >> /etc/bash.bashrc \
    && echo '[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"' >> /etc/bash.bashrc \
    && echo 'export PATH="$HOME/.dotnet/tools:$PATH"' >> /etc/bash.bashrc

RUN . ${NVM_DIR}/nvm.sh && npm install -g @anthropic-ai/claude-code

RUN useradd -m -s /bin/bash dev \
    && echo "dev ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

RUN cp /root/.local/bin/uv /usr/local/bin/uv \
    && cp /root/.local/bin/uvx /usr/local/bin/uvx

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /workspace

ENTRYPOINT ["/entrypoint.sh"]
'@

    if ($DevContainer) {
        # Devcontainer flavor: same workspace contract, Microsoft base image
        # (https://github.com/devcontainers/images/tree/main/src/dotnet).
        # The base ships the .NET 10 SDK, git, curl, sudo, locales, and the
        # non-root 'vscode' user; we add the side-by-side 8/9 SDKs, node +
        # Claude Code, tmux, gosu, and python3. If the 1-10.0 tag is not yet
        # published for your region/registry, drop to 1-9.0-bookworm.
        $dockerfile = @'
FROM mcr.microsoft.com/devcontainers/dotnet:1-10.0-bookworm

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    tmux gosu unzip python3 python3-venv python3-pip \
    && rm -rf /var/lib/apt/lists/*

# Side-by-side .NET SDKs 8 and 9 alongside the image's 10 (stack expects 8/9/10)
RUN curl -fsSL https://dot.net/v1/dotnet-install.sh -o /tmp/dotnet-install.sh \
    && chmod +x /tmp/dotnet-install.sh \
    && /tmp/dotnet-install.sh --channel 8.0 --install-dir /usr/share/dotnet \
    && /tmp/dotnet-install.sh --channel 9.0 --install-dir /usr/share/dotnet \
    && rm /tmp/dotnet-install.sh

ENV DOTNET_CLI_TELEMETRY_OPTOUT=1

# nvm + Node.js 18/20/22 (system-wide) + Claude Code CLI under default node 22
ENV NVM_DIR=/usr/local/nvm
RUN mkdir -p ${NVM_DIR} \
    && curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash \
    && . ${NVM_DIR}/nvm.sh \
    && nvm install 18 \
    && nvm install 20 \
    && nvm install 22 \
    && nvm alias default 22 \
    && nvm cache clear

RUN echo 'export NVM_DIR="/usr/local/nvm"' >> /etc/bash.bashrc \
    && echo '[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"' >> /etc/bash.bashrc \
    && echo 'export PATH="$HOME/.dotnet/tools:$PATH"' >> /etc/bash.bashrc

RUN . ${NVM_DIR}/nvm.sh && npm install -g @anthropic-ai/claude-code

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

WORKDIR /workspace

ENTRYPOINT ["/entrypoint.sh"]
'@
    }

    Set-Content -Path "$ProjectDir\Dockerfile" -Value $dockerfile -NoNewline

    # Default entrypoint for the base image (overridden by mount at runtime)
    $defaultEntrypoint = @'
#!/bin/bash
exec /bin/bash -l
'@

    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText("$ProjectDir\entrypoint.sh", $defaultEntrypoint.Replace("`r`n", "`n"), $utf8NoBom)

    Write-Host "Building image '$ImageName' via $Engine..." -ForegroundColor Cyan
    & $Engine build -t $ImageName $ProjectDir
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Image build failed ($Engine)."
        return
    }
    Write-Host "Image '$ImageName' built successfully." -ForegroundColor Green
}
else {
    Write-Host "Image '$ImageName' already exists. Use -RebuildImage to force rebuild." -ForegroundColor DarkGray
}

# --- Write provision.py (mounted into container, runs on each start) ---

$provisionPy = @'
#!/usr/bin/env python3
"""
provision.py — Clone repos from manifest into the workspace.
Runs inside the container on each startup. Idempotent: skips existing repos.
"""

import glob
import json
import os
import re
import subprocess
import sys

MANIFEST  = "/mnt/manifest.json"
SHELF     = "/mnt/shelf"
WORKSPACE = "/workspace"


def resolve_pkg_id(pkg_dir):
    """Package id from the newest .nupkg (Grade.Cli.0.6.7.nupkg -> Grade.Cli).
    Don't assume the id is 'grade' — the tool command name and the package id
    differ, and `dotnet tool install` needs the package id."""
    nupkgs = glob.glob(os.path.join(pkg_dir, "*.nupkg"))
    if not nupkgs:
        return None
    newest = max(nupkgs, key=os.path.getmtime)
    base = os.path.basename(newest)[:-len(".nupkg")]
    return re.sub(r"(\.\d+){2,4}$", "", base)


def run(cmd):
    result = subprocess.run(cmd, capture_output=True, text=True)
    if result.stdout.strip():
        for line in result.stdout.strip().splitlines():
            print(f"    {line}")
    if result.returncode != 0:
        print(f"    ERROR: {result.stderr.strip()}", file=sys.stderr)
        return False
    return True


def resolve_source(name, declared_source):
    """Shelf path for local sources, direct URL for remotes."""
    if declared_source.startswith(("http://", "https://", "git@")):
        return declared_source
    shelf_path = os.path.join(SHELF, name)
    if os.path.isdir(shelf_path):
        return shelf_path
    return None


def clone_repo(label, shelf_name, source, ref, target):
    """Clone a repo if not already present. Returns True if freshly cloned."""
    git_dir = os.path.join(target, ".git")
    if os.path.isdir(git_dir) or os.path.isfile(git_dir):
        print(f"  {label}: already present — skipping.")
        return False

    src = resolve_source(shelf_name, source)
    if src is None:
        print(f"  {label}: source not found (shelf/{shelf_name} missing, not a URL).")
        return False

    print(f"  {label}: cloning from {src}...")
    os.makedirs(os.path.dirname(target), exist_ok=True)

    clone_cmd = ["git", "clone"]
    # Local sources: force a real copy so the clone shares no object bytes with
    # the read-only shelf mount (fully container-owned). Omitted for URLs.
    if not src.startswith(("http://", "https://", "git@")):
        clone_cmd.append("--no-local")
    clone_cmd += [src, target]

    if not run(clone_cmd):
        return False

    if ref:
        run(["git", "-C", target, "checkout", ref])

    return True


def main():
    if not os.path.isfile(MANIFEST):
        print("No manifest at /mnt/manifest.json — skipping provisioning.")
        return

    with open(MANIFEST) as f:
        manifest = json.load(f)

    # --- Payload (GRAD+E method docs — read-only by convention) ---
    payload = manifest.get("payload")
    if payload:
        print("Provisioning payload...")
        clone_repo("payload", "payload",
                   payload.get("source", ""),
                   payload.get("ref", ""),
                   os.path.join(WORKSPACE, "payload"))

    # --- Grade tool ---
    grade = manifest.get("grade")
    if grade:
        print("Provisioning grade...")
        grade_dir = os.path.join(WORKSPACE, "grade")
        clone_repo("grade", "grade",
                   grade.get("source", ""),
                   grade.get("ref", ""),
                   grade_dir)

        project = grade.get("project", "")
        sentinel = os.path.expanduser("~/.grade-installed")
        if project and not os.path.isfile(sentinel):
            proj_path = os.path.join(grade_dir, project)
            if os.path.isfile(proj_path):
                print("  grade: building...")
                if run(["dotnet", "pack", proj_path, "-c", "Release", "-o", "/tmp/grade-pkg"]):
                    pkg_id = resolve_pkg_id("/tmp/grade-pkg")
                    if pkg_id is None:
                        print("  grade: no .nupkg produced — install skipped.")
                    elif run(["dotnet", "tool", "install", "--global",
                              "--add-source", "/tmp/grade-pkg", pkg_id]):
                        open(sentinel, "w").close()
                        print(f"  grade: installed '{pkg_id}' to PATH.")
            else:
                print(f"  grade: project not found at {proj_path} — build skipped.")

    # --- Target repos ---
    repos = manifest.get("repos", [])
    if repos:
        print("Provisioning target repos...")
        repos_dir = os.path.join(WORKSPACE, "repos")
        os.makedirs(repos_dir, exist_ok=True)

        for repo in repos:
            name = repo["name"]
            target = os.path.join(repos_dir, name)
            cloned = clone_repo(name, name,
                                repo.get("source", ""),
                                repo.get("ref", ""),
                                target)

            if cloned:
                # --------------------------------------------------------
                # Post-clone hooks — update when grade CLI verbs finalize.
                # Sequence: init -> register -> pool import
                # --------------------------------------------------------

                # Hook 1: Initialize repo for grade tracking
                # run(["grade", "init", target])

                # Hook 2: Register as a portfolio root
                # run(["grade", "register", target])

                # Hook 3: Import a groomed work-graph (pool file)
                pool = repo.get("pool", "")
                if pool:
                    pool_path = os.path.join(SHELF, "pools", os.path.basename(pool))
                    if os.path.isfile(pool_path):
                        # run(["grade", "pool", "import", "--repo", target, pool_path])
                        print(f"  {name}: pool file ready at {pool_path} (import hook pending)")
                    else:
                        print(f"  {name}: pool file not found: {pool_path}")

    print("Provisioning complete.")


if __name__ == "__main__":
    main()
'@

# Nest the provisioner's working root under the run name (matches the bind mount).
$provisionPy = $provisionPy.Replace('WORKSPACE = "/workspace"', ('WORKSPACE = "/workspace/' + $Name + '"'))

$utf8NoBom = New-Object System.Text.UTF8Encoding $false
[System.IO.File]::WriteAllText("$ProjectDir\provision.py", $provisionPy.Replace("`r`n", "`n"), $utf8NoBom)

# --- Write grade-specific entrypoint (mounted over base image's /entrypoint.sh) ---

$entrypoint = @'
#!/bin/bash
set -e

# --- Root-level setup ---

chown -R dev:dev /home/dev 2>/dev/null || true

# tmux
if [ ! -f /home/dev/.tmux.conf ]; then
    cat > /home/dev/.tmux.conf << 'TMUXCONF'
set -g mouse on
set -g history-limit 100000
bind-key P command-prompt -p 'Save history to file:' -I '~/tmux.history' 'capture-pane -S - ; save-buffer %1 ; delete-buffer'
TMUXCONF
    chown dev:dev /home/dev/.tmux.conf
fi

# Git config
gosu dev git config --global init.defaultBranch main
[ -n "$GIT_USER_NAME" ] && gosu dev git config --global user.name "$GIT_USER_NAME"
[ -n "$GIT_USER_EMAIL" ] && gosu dev git config --global user.email "$GIT_USER_EMAIL"

# Claude Code config
mkdir -p /home/dev/.claude
if [ ! -f /home/dev/.claude/settings.json ]; then
    echo '{"attribution":{"commit":""}}' > /home/dev/.claude/settings.json
fi
chown -R dev:dev /home/dev/.claude

# Token-auth mode: skip the interactive login/onboarding gate. The flag is
# UNDOCUMENTED internal state (community-standard container workaround) —
# re-verify after CLI updates. Seeded only when a token is present and no
# state file exists; browser-mode containers keep the normal first-run flow.
if [ -n "$CLAUDE_CODE_OAUTH_TOKEN" ] && [ ! -f /home/dev/.claude.json ]; then
    echo '{"hasCompletedOnboarding": true}' > /home/dev/.claude.json
    chown dev:dev /home/dev/.claude.json
fi

# --- Provision repos from manifest ---
if [ -f /provision.py ]; then
    echo ""
    echo "=== Provisioning workspace ==="
    gosu dev python3 /provision.py
    chown -R dev:dev /workspace 2>/dev/null || true
    echo ""
fi

# --- Drop to dev user ---
cd "$(ls -d /workspace/repos/*/ 2>/dev/null | head -n1 || echo /workspace)"
exec gosu dev /bin/bash -l
'@

# Nest the working root under the run name — the bind mount target is /workspace/<Name>.
$entrypoint = $entrypoint.Replace('/workspace', "/workspace/$Name")

if ($DevContainer) {
    # Same entrypoint contract, devcontainer user: the base image ships 'vscode'.
    $entrypoint = $entrypoint.Replace('dev:dev', "${ContainerUser}:${ContainerUser}").Replace('/home/dev', "/home/$ContainerUser").Replace('gosu dev', "gosu $ContainerUser")
}

[System.IO.File]::WriteAllText("$ProjectDir\entrypoint-grade.sh", $entrypoint.Replace("`r`n", "`n"), $utf8NoBom)

# --- Generate .env ---

$gitName  = try { git config --global user.name  2>$null } catch { $null }
$gitEmail = try { git config --global user.email 2>$null } catch { $null }
if (-not $gitName)  { $gitName  = "Your Name" }
if (-not $gitEmail) { $gitEmail = "you@example.com" }

# Auth — two routes, both supported; pick up whichever the host has:
#   ANTHROPIC_API_KEY       — API billing (takes precedence inside Claude Code)
#   CLAUDE_CODE_OAUTH_TOKEN — subscription (Pro/Max), minted by `claude setup-token`
$apiKey     = $env:ANTHROPIC_API_KEY
$oauthToken = $env:CLAUDE_CODE_OAUTH_TOKEN

$authLines = @()
if ($apiKey)     { $authLines += "ANTHROPIC_API_KEY=$apiKey" }
if ($oauthToken) { $authLines += "CLAUDE_CODE_OAUTH_TOKEN=$oauthToken" }
if ($apiKey -and $oauthToken) {
    Write-Host "WARNING: ANTHROPIC_API_KEY and CLAUDE_CODE_OAUTH_TOKEN are both set." -ForegroundColor Yellow
    Write-Host "         The API key takes precedence inside Claude Code — this run bills the API." -ForegroundColor Yellow
}
if (-not $apiKey -and -not $oauthToken) {
    # No auth on the host: keep the fill-in-by-hand placeholder (API route).
    # Never written when a token is present — a bogus key outranks a real token.
    $authLines += "ANTHROPIC_API_KEY=sk-ant-your-key-here"
}
$needsKeyEdit = (-not $apiKey -and -not $oauthToken)

# Token-age nudge: setup-token tokens expire after ~a year, and the person who
# hits that is future-you in a fresh workspace after a long gap. Cheap heuristic:
# stamp when this host first provisioned with a given token; warn near the horizon.
if ($oauthToken) {
    $stampPath = Join-Path $WorkRoot ".claude-token-age.json"
    $sha256 = [System.Security.Cryptography.SHA256]::Create()
    $tokenHash = [System.BitConverter]::ToString($sha256.ComputeHash([System.Text.Encoding]::UTF8.GetBytes($oauthToken))).Replace("-", "")
    $stamps = @{}
    if (Test-Path $stampPath) {
        try {
            (Get-Content $stampPath -Raw | ConvertFrom-Json).PSObject.Properties |
                ForEach-Object { $stamps[$_.Name] = $_.Value }
        } catch { }  # unreadable stamp file — start fresh
    }
    if (-not $stamps.ContainsKey($tokenHash)) {
        $stamps[$tokenHash] = (Get-Date).ToString("o")
        $stamps | ConvertTo-Json | Set-Content -Path $stampPath
    }
    elseif (((Get-Date) - [datetime]$stamps[$tokenHash]).TotalDays -gt 335) {
        Write-Host "WARNING: this CLAUDE_CODE_OAUTH_TOKEN was first used here over 11 months ago." -ForegroundColor Yellow
        Write-Host "         Tokens expire after a year — re-run 'claude setup-token' if auth fails." -ForegroundColor Yellow
    }
}

$envContent = ($authLines + @("GIT_USER_NAME=$gitName", "GIT_USER_EMAIL=$gitEmail")) -join "`n"

Set-Content -Path "$ProjectDir\.env" -Value $envContent

# --- Generate run script ---

$rmFlag = if ($Ephemeral) { " --rm" } else { "" }

$runScript = @"
# Run script for GRAD+E workspace: $Name (engine: $Engine)
# Terminal 1: Run this script
# Terminal 2: $Engine exec -it -u $ContainerUser $ContainerName /bin/bash -l
# Restart:    $Engine start -ai $ContainerName
#
# To add a repo later:
#   1. Edit $ProjectDir\manifest.json (add entry to "repos")
#   2. For local repos: git clone --bare <source> $ProjectDir\shelf\<name>
#   3. Restart the container — provision.py picks up new entries automatically.
chcp 65001 | Out-Null
$Engine run -it$rmFlag ``
    --name $ContainerName ``
    --env-file "$ProjectDir\.env" ``
    -v "$ProjectDir\entrypoint-grade.sh:/entrypoint.sh" ``
    -v "$ProjectDir\provision.py:/provision.py:ro" ``
    -v "$ProjectDir\shelf:/mnt/shelf:ro" ``
    -v "$ProjectDir\manifest.json:/mnt/manifest.json:ro" ``
    -v "$ProjectDir\out:/workspace/$Name" ``
    -v "$ProjectDir\remotehome:/home/$ContainerUser" ``
    $ImageName
"@

Set-Content -Path "$WorkRoot\Run-$Name.ps1" -Value $runScript

# --- Kickoff prompt (opt-in via -KickoffPrompt) ---

if ($KickoffPrompt) { Write-KickoffPrompt -PayloadPath $PayloadSource -RunName $Name }

# --- Summary ---

Write-Host ""
Write-Host "Done! Workspace '$Name' is ready." -ForegroundColor Green
Write-Host ""
Write-Host "  Project folder:  $ProjectDir" -ForegroundColor White
Write-Host "  Image ($Engine): $ImageName" -ForegroundColor White
Write-Host "  Run script:      $WorkRoot\Run-$Name.ps1" -ForegroundColor White
Write-Host ""
Write-Host "  Shelf:           $ProjectDir\shelf" -ForegroundColor White
Write-Host "  Manifest:        $ProjectDir\manifest.json" -ForegroundColor White
Write-Host "  Workspace:       $ProjectDir\out  ->  /workspace/$Name" -ForegroundColor White
Write-Host ""
Write-Host "Layout inside container:" -ForegroundColor Cyan
Write-Host "  /workspace/$Name/payload/    method docs (read-only by convention)" -ForegroundColor White
if ($mf.grade) {
    Write-Host "  /workspace/$Name/grade/      grade source (built + installed to PATH)" -ForegroundColor White
}
foreach ($repo in $mf.repos) {
    Write-Host "  /workspace/$Name/repos/$($repo.name)/" -ForegroundColor White
}
Write-Host ""
Write-Host "Usage:" -ForegroundColor Cyan
Write-Host "  Terminal 1:  $WorkRoot\Run-$Name.ps1" -ForegroundColor White
Write-Host "  Terminal 2:  $Engine exec -it -u $ContainerUser $ContainerName /bin/bash -l" -ForegroundColor White
Write-Host ""
Write-Host "Adding a repo later:" -ForegroundColor Cyan
Write-Host "  1. Edit $ProjectDir\manifest.json" -ForegroundColor White
Write-Host "  2. Local repos: git clone --bare <source> $ProjectDir\shelf\<name>" -ForegroundColor White
Write-Host "  3. Restart the container." -ForegroundColor White
Write-Host ""

if ($needsKeyEdit) {
    Write-Host "WARNING: No auth found — edit the API key in $ProjectDir\.env, or set CLAUDE_CODE_OAUTH_TOKEN (subscription; 'claude setup-token') and re-provision." -ForegroundColor Yellow
}
