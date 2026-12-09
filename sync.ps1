# Humo English — Sync Script (Windows PowerShell)
# Commits and pushes changes to GitHub. Refuses to run without internet.
# Usage: .\sync.ps1 "commit message"

param(
    [string]$Message = "sync: work in progress"
)

$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RootDir

# Check internet connectivity to github.com
try {
    $resp = Invoke-WebRequest -Uri "https://github.com" -Method Head -TimeoutSec 5 -UseBasicParsing
    if ($resp.StatusCode -lt 200 -or $resp.StatusCode -ge 400) {
        throw "Unexpected status $($resp.StatusCode)"
    }
} catch {
    Write-Error "[ERROR] No internet connection (cannot reach github.com). Refusing to sync. Your changes are ONLY on the flash drive!"
    exit 1
}

try {
    git remote get-url origin 2>$null | Out-Null
} catch {
    Write-Error "[ERROR] No 'origin' remote configured. Add it first: git remote add origin https://github.com/<USER>/<REPO>.git"
    exit 1
}

$status = git status --porcelain
if ($status) {
    git add -A
    git commit -m "$Message"
} else {
    Write-Host "[INFO] Working tree clean, checking for unpushed commits..."
}

$unpushed = git log --branches --not --remotes --oneline 2>$null
if ($unpushed) {
    Write-Host "[INFO] Pushing commits to origin..."
    git push
    Write-Host "[OK] Synced with GitHub!"
} else {
    Write-Host "[OK] Everything is already up to date with GitHub."
}
