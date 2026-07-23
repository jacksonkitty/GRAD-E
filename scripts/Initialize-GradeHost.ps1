#requires -Version 5.1
<#
.SYNOPSIS
    One-time host bootstrap for GRAD+E: folders, repo, staged scripts, and the
    subscription-token walkthrough. Idempotent — safe to re-run.

.DESCRIPTION
    1. Ensures C:\src\repos exists.
    2. Ensures C:\work exists (the workspace root the provisioners use).
    3. Clones the GRAD-E repo (development branch) into C:\src\repos\grad-e,
       or fast-forwards it if it is already there.
    4. Copies the provisioning scripts from the repo's scripts\ into C:\work.
    5. Reports exactly what was done.
    6-8. Walks the CLAUDE_CODE_OAUTH_TOKEN setup: encourages `claude setup-token`,
       stores the pasted token at User scope, and refreshes the current session
       from the registry so this shell can provision immediately.

.EXAMPLE
    .\Initialize-GradeHost.ps1
#>
[CmdletBinding()]
param(
    [string]$RepoUrl  = 'https://github.com/jacksonkitty/GRAD-E.git',
    [string]$Branch   = 'development',
    [string]$RepoDir  = 'C:\src\repos\grad-e',
    [string]$WorkRoot = 'C:\work'
)

$ErrorActionPreference = 'Stop'
$done = New-Object System.Collections.Generic.List[string]

function Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Note($msg) { Write-Host "    $msg" -ForegroundColor DarkGray }

# --- 1 & 2. Folders --------------------------------------------------------
Step "Ensuring folders"
foreach ($dir in @((Split-Path -Parent $RepoDir), $WorkRoot)) {
    if (-not (Test-Path $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
        $done.Add("Created $dir")
    }
    else {
        $done.Add("$dir already existed")
    }
}

# --- 3. The repo ------------------------------------------------------------
Step "Fetching GRAD-E ($Branch)"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    throw "git is not on PATH — install Git for Windows first."
}
if (Test-Path (Join-Path $RepoDir '.git')) {
    git -C $RepoDir fetch origin 2>&1 | ForEach-Object { Note $_ }
    git -C $RepoDir checkout $Branch 2>&1 | ForEach-Object { Note $_ }
    git -C $RepoDir pull --ff-only origin $Branch 2>&1 | ForEach-Object { Note $_ }
    if ($LASTEXITCODE -ne 0) { throw "Updating $RepoDir failed — see git output above." }
    $done.Add("Updated existing clone at $RepoDir ($Branch, fast-forward only)")
}
else {
    git clone --branch $Branch $RepoUrl $RepoDir 2>&1 | ForEach-Object { Note $_ }
    if ($LASTEXITCODE -ne 0) { throw "Clone failed — see git output above." }
    $done.Add("Cloned $RepoUrl ($Branch) -> $RepoDir")
}

# --- 4. Stage the provisioning scripts --------------------------------------
Step "Staging provisioning scripts into $WorkRoot"
$scriptsDir = Join-Path $RepoDir 'scripts'
if (Test-Path $scriptsDir) {
    Copy-Item -Path (Join-Path $scriptsDir '*.ps1') -Destination $WorkRoot -Force
    $staged = (Get-ChildItem (Join-Path $scriptsDir '*.ps1')).Name -join ', '
    $done.Add("Copied to ${WorkRoot}: $staged")
}
else {
    Write-Host "    WARNING: $scriptsDir not found on branch '$Branch' — nothing staged." -ForegroundColor Yellow
    $done.Add("No scripts staged ($scriptsDir absent)")
}

# --- 5. Explain what was done ------------------------------------------------
Write-Host ""
Write-Host "════════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host " Host bootstrap complete" -ForegroundColor Green
Write-Host "════════════════════════════════════════════════════════" -ForegroundColor Green
$done | ForEach-Object { Write-Host "  • $_" -ForegroundColor White }
Write-Host ""
Write-Host "Next: provision a workspace with New-Workspace.ps1 or New-GradeWorkspace.ps1" -ForegroundColor White
Write-Host "(both now staged in $WorkRoot; full walkthrough: $RepoDir\launch\RUNNING.md)." -ForegroundColor White
Write-Host ""

# --- 6-8. Subscription token ---------------------------------------------------
$regToken = (Get-ItemProperty -Path 'HKCU:\Environment' -ErrorAction SilentlyContinue).CLAUDE_CODE_OAUTH_TOKEN
if ($regToken) {
    Step "Auth: CLAUDE_CODE_OAUTH_TOKEN already stored at User scope — nothing to do."
    # Refresh this session from the registry, in case the var predates this shell.
    $env:CLAUDE_CODE_OAUTH_TOKEN = $regToken
    Note "Current session refreshed from the registry; provisioning will pick it up."
}
else {
    Step "Auth: no CLAUDE_CODE_OAUTH_TOKEN found"
    Write-Host ""
    Write-Host "  To run workspaces on your Claude subscription (no per-workspace browser" -ForegroundColor White
    Write-Host "  login), mint a long-lived token now — one browser approval, lasts about" -ForegroundColor White
    Write-Host "  a year:" -ForegroundColor White
    Write-Host ""
    Write-Host "      claude setup-token" -ForegroundColor Cyan
    Write-Host ""
    $token = Read-Host "  Paste the token here to store it (or press Enter to skip)"
    if ($token) {
        [Environment]::SetEnvironmentVariable("CLAUDE_CODE_OAUTH_TOKEN", $token, "User")
        $env:CLAUDE_CODE_OAUTH_TOKEN = (Get-ItemProperty HKCU:\Environment).CLAUDE_CODE_OAUTH_TOKEN
        Write-Host ""
        Write-Host "  Stored at User scope and loaded into this session." -ForegroundColor Green
        Write-Host "  NOTE: other terminals opened before now won't see it — fully restart" -ForegroundColor DarkGray
        Write-Host "  the terminal app (new tabs are not enough), or run:" -ForegroundColor DarkGray
        Write-Host '      $env:CLAUDE_CODE_OAUTH_TOKEN = (Get-ItemProperty HKCU:\Environment).CLAUDE_CODE_OAUTH_TOKEN' -ForegroundColor DarkGray
    }
    else {
        Write-Host ""
        Write-Host "  Skipped. When you have a token, store it with:" -ForegroundColor White
        Write-Host '      [Environment]::SetEnvironmentVariable("CLAUDE_CODE_OAUTH_TOKEN", "<paste token>", "User")' -ForegroundColor Cyan
        Write-Host "  and load it into an already-open session with:" -ForegroundColor White
        Write-Host '      $env:CLAUDE_CODE_OAUTH_TOKEN = (Get-ItemProperty HKCU:\Environment).CLAUDE_CODE_OAUTH_TOKEN' -ForegroundColor Cyan
    }
}
