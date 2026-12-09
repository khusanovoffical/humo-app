# Humo English — Portable Start Script (Windows PowerShell)
# Usage: .\start.ps1

$ErrorActionPreference = "Stop"
$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RootDir

# Keep temp files on the flash drive (never pollute host C:\Users\...)
$TmpDir = Join-Path $RootDir "tmp"
New-Item -ItemType Directory -Force -Path $TmpDir | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $RootDir "notes") | Out-Null
$env:TMPDIR = $TmpDir
$env:TEMP = $TmpDir
$env:TMP = $TmpDir

# Set repo-local git identity (never touches global ~/.gitconfig)
if (Test-Path (Join-Path $RootDir ".git")) {
    $name = git config --local user.name 2>$null
    if (-not $name) { git config --local user.name "Humo Developer" }
    $email = git config --local user.email 2>$null
    if (-not $email) { git config --local user.email "dev@humoenglish.local" }
    git config --local core.symlinks false
}

# Check remote & warn about unpushed commits
$hasOrigin = $false
try { git remote get-url origin 2>$null | Out-Null; $hasOrigin = $true } catch { $hasOrigin = $false }

if ($hasOrigin) {
    $unpushed = git log --branches --not --remotes --oneline 2>$null
    if ($unpushed) {
        Write-Warning "You have unpushed local commits:"
        $unpushed | Write-Host
    }
    Write-Host "[INFO] Pulling latest changes from GitHub..."
    try { git pull --rebase } catch { Write-Warning "git pull failed (offline or conflict). Continuing with local copy." }
} else {
    Write-Host "[INFO] No 'origin' remote configured yet. Working locally."
}

# Launch editor with user data & extensions kept on the drive
$EditorData = Join-Path $RootDir ".editor-data"
$EditorExt = Join-Path $RootDir ".editor-extensions"
New-Item -ItemType Directory -Force -Path $EditorData | Out-Null
New-Item -ItemType Directory -Force -Path $EditorExt | Out-Null

if (Get-Command antigravity -ErrorAction SilentlyContinue) {
    Write-Host "[INFO] Opening Antigravity..."
    antigravity --user-data-dir "$EditorData" --extensions-dir "$EditorExt" "$RootDir"
} elseif (Get-Command code -ErrorAction SilentlyContinue) {
    Write-Host "[INFO] Opening VS Code..."
    code --user-data-dir "$EditorData" --extensions-dir "$EditorExt" "$RootDir"
} else {
    Write-Host "[INFO] No GUI editor (antigravity/code) found in PATH. Edit files in: $RootDir"
}

Write-Host ""
Write-Host "============================================================"
Write-Host " REMINDER: Before removing the flash drive, run .\sync.ps1"
Write-Host "           to commit and push your changes to GitHub!"
Write-Host "============================================================"
