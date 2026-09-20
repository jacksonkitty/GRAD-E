param(
    [Parameter(Mandatory)]
    [string]$Name,

    [Parameter(Mandatory)]
    [string]$Source,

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

$WorkRoot = "C:\work"
$ProjectDir = "$WorkRoot\$Name"
$ArchiveDir = "$WorkRoot\archive"
# Container flavor: classic hand-rolled Ubuntu base (user 'dev'), or -DevContainer —
# the Microsoft devcontainers .NET base (user 'vscode'). Separate image names, so
# both flavors coexist on the same host. The names are also distinct from
# New-GradeWorkspace's: THIS script's entrypoint is baked into the image and must
# match the /workspace/<run name> mount contract (RUN_NAME via .env), while
# New-GradeWorkspace mounts its own entrypoint over the image default — sharing
# an image name would let one script's baked default betray the other's containers.
$ContainerUser = if ($DevContainer) { "vscode" } else { "dev" }
$ImageName = if ($DevContainer) { "claude-devc-ws-base" } else { "claude-dev-ws-base" }
$ContainerName = "claude-dev-$($Name.ToLower())"

# Container engine: docker (default) or wslc — Microsoft's WSL Containers
# (docker-compatible CLI, WSL 2.9.3+ preview; no Docker Desktop needed).
# Same Dockerfiles, mounts, and run-script verbs either way. The wslc path is
# UNPROVEN until a throwaway workspace passes the live punch list: restart
# (`start -ai`), `--env-file`, and `:ro` Windows-path mounts.
if ($Docker) {
    if (-not (Get-Command $Engine -ErrorAction SilentlyContinue)) {
        Write-Error "Container engine '$Engine' not found on PATH$(if ($Engine -eq 'wslc') { ' (wslc needs the WSL 2.9.3+ preview)' })."
        return
    }
    if ($Engine -eq 'wslc') {
        Write-Host "NOTE: -Engine wslc is preview — restart/mount semantics unproven here; live-proof a throwaway workspace before a real run." -ForegroundColor Yellow
    }
}

# ============================================================
# PART 1: MAKE WORKSPACE (always runs)
# ============================================================

# --- Step 1: Archive old workspaces ---

if (-not $SkipArchive) {
    $SkipNames = @("active", "archive", $Name)

    Write-Host "Archiving old workspaces..." -ForegroundColor Cyan

    if (-not (Test-Path $ArchiveDir)) {
        New-Item -ItemType Directory -Path $ArchiveDir -Force | Out-Null
    }

    $folders = Get-ChildItem -Path $WorkRoot -Directory |
        Where-Object { $_.Name -notin $SkipNames }

    foreach ($folder in $folders) {
        $zipName = "$($folder.Name).zip"
        $zipPath = Join-Path $ArchiveDir $zipName

        # If zip already exists, append timestamp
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

# --- Step 2: Create folder structure ---

if (Test-Path $ProjectDir) {
    Write-Error "Project '$Name' already exists at $ProjectDir"
    return
}

Write-Host "Creating workspace at $ProjectDir..." -ForegroundColor Cyan
New-Item -ItemType Directory -Path "$ProjectDir\source" -Force | Out-Null
New-Item -ItemType Directory -Path "$ProjectDir\out" -Force | Out-Null
New-Item -ItemType Directory -Path "$ProjectDir\remotehome" -Force | Out-Null

# --- Step 3: Copy source ---

if (-not (Test-Path $Source)) {
    Write-Error "Source path '$Source' does not exist."
    return
}

Write-Host "Copying source from $Source..." -ForegroundColor Cyan
Copy-Item -Path "$Source\*" -Destination "$ProjectDir\source" -Recurse -Force
Write-Host "Source copied." -ForegroundColor Green

# ============================================================
# Exit here if no Docker
# ============================================================

if (-not $Docker) {
    Write-Host ""
    Write-Host "Workspace '$Name' is ready (no container)." -ForegroundColor Green
    Write-Host "  Project folder: $ProjectDir" -ForegroundColor White
    Write-Host "  Source:         $ProjectDir\source" -ForegroundColor White
    Write-Host "  Output:         $ProjectDir\out" -ForegroundColor White
    return
}

# ============================================================
# PART 2: MAKE CONTAINER (only with -Docker)
# ============================================================

# --- Step 4: Ensure base image exists ---

$imageExists = & $Engine images -q $ImageName 2>$null
$shouldBuild = (-not $imageExists) -or $RebuildImage

if ($shouldBuild) {

    # Write Dockerfile to project dir
    $dockerfile = @'
FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

# Base tools
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    wget \
    git \
    ca-certificates \
    gnupg \
    build-essential \
    sudo \
    unzip \
    tmux \
    gosu \
    libicu-dev \
    locales \
    && rm -rf /var/lib/apt/lists/*

# Generate UTF-8 locale
RUN sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen && locale-gen
ENV LANG=en_US.UTF-8
ENV LC_ALL=en_US.UTF-8

# .NET SDKs (8, 9, 10 side by side)
RUN wget https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh \
    && chmod +x /tmp/dotnet-install.sh \
    && /tmp/dotnet-install.sh --channel 8.0 --install-dir /usr/share/dotnet \
    && /tmp/dotnet-install.sh --channel 9.0 --install-dir /usr/share/dotnet \
    && /tmp/dotnet-install.sh --channel 10.0 --install-dir /usr/share/dotnet \
    && ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet \
    && rm /tmp/dotnet-install.sh

ENV DOTNET_ROOT=/usr/share/dotnet
ENV DOTNET_CLI_TELEMETRY_OPTOUT=1

# Python (default from Ubuntu 24.04)
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 \
    python3-venv \
    python3-pip \
    && ln -sf /usr/bin/python3 /usr/bin/python \
    && rm -rf /var/lib/apt/lists/*

# uv (fast Python package manager)
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:${PATH}"

# nvm + Node.js 18, 20, 22
ENV NVM_DIR=/usr/local/nvm
RUN mkdir -p ${NVM_DIR} \
    && curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.1/install.sh | bash \
    && . ${NVM_DIR}/nvm.sh \
    && nvm install 18 \
    && nvm install 20 \
    && nvm install 22 \
    && nvm alias default 22 \
    && nvm cache clear

# Make nvm available in non-interactive shells
RUN echo 'export NVM_DIR="/usr/local/nvm"' >> /etc/bash.bashrc \
    && echo '[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"' >> /etc/bash.bashrc \
    && echo 'export PATH="$HOME/.dotnet/tools:$PATH"' >> /etc/bash.bashrc

# Claude Code CLI (installed under default node 22)
RUN . ${NVM_DIR}/nvm.sh && npm install -g @anthropic-ai/claude-code

# Create non-root user with sudo access
RUN useradd -m -s /bin/bash dev \
    && echo "dev ALL=(ALL) NOPASSWD:ALL" >> /etc/sudoers

# nvm available system-wide (dev user's .bashrc gets wiped by volume mount)
# Already added to /etc/bash.bashrc above — no per-user config needed

# uv — install system-wide so volume mounts don't hide it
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

    # Write entrypoint.sh with LF line endings
    $entrypoint = @'
#!/bin/bash

# Working root: /workspace/<run name> — the persisted bind mount target.
# RUN_NAME arrives via the container env (.env). Without it we fall back to
# /workspace, LOUDLY: the bind mount lives at /workspace/<run name>, so a
# fallback tree is container-local and NOT persisted.
DEST="/workspace/${RUN_NAME}"
if [ -z "$RUN_NAME" ]; then
    echo "WARNING: RUN_NAME is not set — using /workspace, which is NOT the persisted run dir."
    DEST="/workspace"
fi
mkdir -p "$DEST"

# Seed the run dir from the read-only /source ONLY when it is empty.
# The empty-guard is MANDATORY (tooling §6): the run dir is a persisted bind
# mount, so on a restart it carries the run's live git state — an unconditional
# cp -a would clobber refs/HEAD/index/reflog with /source's provision-time
# snapshot (objects survive, refs revert: the looks-like-lost-work signature).
if [ -d "/source" ] && [ "$(ls -A /source 2>/dev/null)" ] && [ ! "$(ls -A "$DEST" 2>/dev/null)" ]; then
    echo "Seeding empty $DEST from /source..."
    cp -a /source/. "$DEST"/
    chown -R dev:dev "$DEST"
    echo "Done. Working on a local copy — host files are untouched."
elif [ -d "/source" ] && [ "$(ls -A /source 2>/dev/null)" ]; then
    echo "$DEST already populated — resuming, NOT re-seeding (empty-guard, tooling §6)."
    chown -R dev:dev "$DEST"
else
    echo "No source mounted at /source — starting with empty run dir."
    chown -R dev:dev "$DEST"
fi

# Ensure dev owns their home
chown -R dev:dev /home/dev

# Set up configs that survive the volume mount (created fresh each startup if missing)

# tmux mouse mode
if [ ! -f /home/dev/.tmux.conf ]; then
    cat > /home/dev/.tmux.conf << 'TMUXCONF'
set -g mouse on
set -g history-limit 100000
bind-key P command-prompt -p 'Save history to file:' -I '~/tmux.history' 'capture-pane -S - ; save-buffer %1 ; delete-buffer'
TMUXCONF
    chown dev:dev /home/dev/.tmux.conf
fi

# Git config (as dev)
gosu dev git config --global init.defaultBranch main
if [ -n "$GIT_USER_NAME" ]; then
    gosu dev git config --global user.name "$GIT_USER_NAME"
fi
if [ -n "$GIT_USER_EMAIL" ]; then
    gosu dev git config --global user.email "$GIT_USER_EMAIL"
fi

# Claude Code — disable commit attribution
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

# Switch to dev user — gosu passes the TTY cleanly
cd "$DEST"
exec gosu dev /bin/bash -l
'@

    if ($DevContainer) {
        # Same entrypoint contract, devcontainer user: the base image ships 'vscode'.
        $entrypoint = $entrypoint.Replace('dev:dev', "${ContainerUser}:${ContainerUser}").Replace('/home/dev', "/home/$ContainerUser").Replace('gosu dev', "gosu $ContainerUser")
    }

    $utf8NoBom = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText("$ProjectDir\entrypoint.sh", $entrypoint.Replace("`r`n", "`n"), $utf8NoBom)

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

# --- Step 5: Generate .env ---

# Try to pull git config from host
$gitName = try { git config --global user.name 2>$null } catch { $null }
$gitEmail = try { git config --global user.email 2>$null } catch { $null }
if (-not $gitName) { $gitName = "Your Name" }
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

# RUN_NAME tells the (image-baked, run-agnostic) entrypoint which /workspace/<name>
# dir is this container's persisted bind mount.
$envContent = ($authLines + @("GIT_USER_NAME=$gitName", "GIT_USER_EMAIL=$gitEmail", "RUN_NAME=$Name")) -join "`n"

Set-Content -Path "$ProjectDir\.env" -Value $envContent

# --- Step 6: Git init in source ---

Write-Host "Initializing git repo..." -ForegroundColor Cyan

$gitignore = @'
# .NET
bin/
obj/
*.user
*.suo
*.vs/
*.DotSettings.user
packages/

# Python
__pycache__/
*.py[cod]
*.egg-info/
dist/
.venv/
venv/
.env

# Node
node_modules/
npm-debug.log*
yarn-debug.log*
.next/
build/

# IDE
.idea/
.vscode/
*.swp
*.swo

# OS
.DS_Store
Thumbs.db
'@

# Don't clobber a repo's own .gitignore (the GRAD-E tree carries the
# .grade/local/ and .claude ignore rules — tooling §4.5); seed one only if absent.
if (-not (Test-Path "$ProjectDir\source\.gitignore")) {
    Set-Content -Path "$ProjectDir\source\.gitignore" -Value $gitignore
}

git init -b main "$ProjectDir\source"
git -C "$ProjectDir\source" add -A
git -C "$ProjectDir\source" commit -m "Initial commit"

# --- Step 7: Generate run script ---

$rmFlag = if ($Ephemeral) { " --rm" } else { "" }

$runScript = @"
# Run script for claude-dev project: $Name (engine: $Engine)
# Terminal 1: Run this script
# Terminal 2: $Engine exec -it -u $ContainerUser $ContainerName /bin/bash -l
# Restart:    $Engine start -ai $ContainerName
chcp 65001 | Out-Null
$Engine run -it$rmFlag ``
    --name $ContainerName ``
    --env-file "$ProjectDir\.env" ``
    -v "$ProjectDir\source:/source:ro" ``
    -v "$ProjectDir\out:/workspace/$Name" ``
    -v "$ProjectDir\remotehome:/home/$ContainerUser" ``
    $ImageName
"@

Set-Content -Path "$WorkRoot\Run-$Name.ps1" -Value $runScript

# --- Step 8: Generate kickoff prompt (opt-in via -KickoffPrompt) ---

if ($KickoffPrompt) {

$kickoffPath = "$Source\launch\kickoff-template.md"
if (-not (Test-Path $kickoffPath)) {
    Write-Host "(kickoff template not found at $kickoffPath — skipping prompt generation)" -ForegroundColor DarkGray
    $promptBlock = $null
}
else {
$kickoffTemplate = Get-Content -Path $kickoffPath -Raw

# Split at the operator-notes divider — only the prompt block goes to the run
$promptBlock = ($kickoffTemplate -split '(?m)^---\s*$')[1].Trim()

# Fill what we can derive; the remaining {{...}} brackets are the human's to complete.
# Single-source workspace: the method and the work are the same tree (the run dir).
$promptBlock = $promptBlock `
    -replace '\{\{Run name\}\}',    $Name `
    -replace '\{\{method root\}\}', "/workspace/$Name" `
    -replace '\{\{work root\}\}',   "/workspace/$Name"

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

}

# --- Step 9: Print summary ---

Write-Host ""
Write-Host "Done! Project '$Name' is ready." -ForegroundColor Green
Write-Host ""
Write-Host "  Project folder:  $ProjectDir" -ForegroundColor White
Write-Host "  Image ($Engine): $ImageName" -ForegroundColor White
Write-Host "  Run script:      $WorkRoot\Run-$Name.ps1" -ForegroundColor White
Write-Host ""
Write-Host "Usage:" -ForegroundColor Cyan
Write-Host "  Terminal 1:  $WorkRoot\Run-$Name.ps1" -ForegroundColor White
Write-Host "  Terminal 2:  $Engine exec -it -u $ContainerUser $ContainerName /bin/bash -l" -ForegroundColor White
Write-Host ""

if ($needsKeyEdit) {
    Write-Host "WARNING: No auth found — edit the API key in $ProjectDir\.env, or set CLAUDE_CODE_OAUTH_TOKEN (subscription; 'claude setup-token') and re-provision." -ForegroundColor Yellow
}
