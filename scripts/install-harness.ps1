#!/usr/bin/env pwsh
# coding-agent-harness installer (PowerShell).
# Usage: install-harness.ps1 [-Tool cursor|claude|both] [-Merge] [-Override] [-Yes] [-Target DIR]
[CmdletBinding()]
param(
  [ValidateSet('cursor','claude','both')] [string]$Tool = 'cursor',
  [switch]$Merge, [switch]$Override, [switch]$Yes,
  [string]$Target = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
$MarkBegin = '<!-- harness:begin -->'; $MarkEnd = '<!-- harness:end -->'
$Mode = if ($Merge) { 'merge' } elseif ($Override) { 'override' } else { 'default' }

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SrcRoot = Split-Path -Parent $ScriptDir
$Manifest = Join-Path $ScriptDir 'harness-install-files.txt'
if (-not (Test-Path $Manifest)) { throw "manifest not found: $Manifest (remote mode: git clone the repo first)" }
New-Item -ItemType Directory -Force -Path $Target | Out-Null

$sections = @('core') + $(switch ($Tool) { 'cursor' { 'cursor' }; 'claude' { 'claude' }; 'both' { @('cursor','claude') } })

function Get-Entries {
  $cur = ''
  foreach ($line in Get-Content $Manifest) {
    if ($line -match '^\s*#' -or $line -match '^\s*$') { continue }
    if ($line -match '^\[(.+)\]$') { $cur = $Matches[1]; continue }
    if ($sections -contains $cur -and $line -match '^(.+?) -> (.+)$') {
      [pscustomobject]@{ Src = $Matches[1]; Dest = $Matches[2] }
    }
  }
}

function Install-Marked([string]$SrcPath, [string]$DestPath) {
  $block = Get-Content $SrcPath -Raw
  # Normalise line endings and strip trailing newline to match source files
  $block = $block.TrimEnd("`r","`n")
  if ($block -notmatch [regex]::Escape($MarkBegin)) { $block = "$MarkBegin`n$block`n$MarkEnd" }
  $rel = $DestPath.Substring($Target.TrimEnd('\','/').Length).TrimStart('\','/')
  if (-not (Test-Path $DestPath)) {
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $DestPath) | Out-Null
    Set-Content -Path $DestPath -Value $block -NoNewline
    # Add trailing newline to match bash behaviour (printf '%s\n')
    Add-Content -Path $DestPath -Value ''
    Write-Host "installed  $rel"
  } elseif ((Get-Content $DestPath -Raw) -notmatch [regex]::Escape($MarkBegin)) {
    # Append harness block with a blank separator line
    Add-Content -Path $DestPath -Value ''
    Add-Content -Path $DestPath -Value $block
    Write-Host "appended   $rel (harness block)"
  } elseif ($Mode -eq 'merge') {
    Write-Host "skipped    $rel (harness block present)"
  } else {
    # default or override: replace the existing harness block in-place.
    # Use a MatchEvaluator scriptblock so the replacement string is treated as a
    # literal value — [regex]::Replace(string, string, string) interprets $1/$0/
    # ${name} in the replacement, which corrupts block content containing those sequences.
    $existing = Get-Content $DestPath -Raw
    $pattern = [regex]::Escape($MarkBegin) + '(?s).*?' + [regex]::Escape($MarkEnd)
    $literal  = $block.TrimEnd()
    $updated  = [regex]::Replace($existing, $pattern, [System.Text.RegularExpressions.MatchEvaluator]{
      param($_m) $literal
    })
    Set-Content -Path $DestPath -Value $updated -NoNewline
    Add-Content -Path $DestPath -Value ''
    Write-Host "updated    $rel (harness block)"
  }
}

function Copy-One([string]$SrcPath, [string]$DestPath) {
  $rel = $DestPath.Substring($Target.TrimEnd('\','/').Length).TrimStart('\','/')
  if ((Test-Path $DestPath) -and $Mode -eq 'merge') { Write-Host "skipped    $rel"; return }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $DestPath) | Out-Null
  Copy-Item $SrcPath $DestPath -Force
  Write-Host "installed  $rel"
}

$entries = @(Get-Entries)

# Conflict scan (default mode): abort if any destination already exists.
if ($Mode -eq 'default') {
  $conflicts = @()
  foreach ($e in $entries) {
    $d = Join-Path $Target $e.Dest
    if ($e.Dest -in @('AGENTS.md','CLAUDE.md')) {
      # Marker-managed: only a conflict if the file exists WITHOUT a harness block
      if ((Test-Path $d) -and ((Get-Content $d -Raw) -notmatch [regex]::Escape($MarkBegin))) {
        $conflicts += $e.Dest
      }
    } else {
      $check = $d.TrimEnd('\','/')
      if (Test-Path $check) { $conflicts += $e.Dest }
    }
  }
  if ($conflicts) {
    Write-Error "Conflicts in target: $($conflicts -join ' '). Use -Merge or -Override."
    exit 1
  }
}

# Override mode: back up conflicting paths before replacing.
if ($Mode -eq 'override') {
  $bk = Join-Path $Target ("harness-backup-" + (Get-Date -Format 'yyyyMMddHHmmss'))
  foreach ($e in $entries) {
    if ($e.Dest -in @('AGENTS.md','CLAUDE.md')) { continue } # marker-managed, not moved
    $d = (Join-Path $Target $e.Dest).TrimEnd('\','/')
    if (Test-Path $d) {
      $bd = Join-Path $bk $e.Dest
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $bd) | Out-Null
      Move-Item $d $bd
      Write-Host "backed up  $($e.Dest)"
    }
  }
  # AGENTS.md / CLAUDE.md: copy into backup (block gets rewritten in place)
  foreach ($f in @('AGENTS.md','CLAUDE.md')) {
    $d = Join-Path $Target $f
    if (Test-Path $d) {
      New-Item -ItemType Directory -Force -Path $bk | Out-Null
      Copy-Item $d (Join-Path $bk $f)
    }
  }
}

# Prompt unless -Yes was supplied.
if (-not $Yes) {
  $ans = Read-Host "Install harness (tool=$Tool, mode=$Mode) into $Target ? [y/N]"
  if ($ans -notin @('y','Y','yes')) { Write-Host 'aborted'; exit 1 }
}

# Install entries.
foreach ($e in $entries) {
  $srcAbs = Join-Path $SrcRoot $e.Src
  $dest   = Join-Path $Target $e.Dest
  if ($e.Dest -in @('AGENTS.md','CLAUDE.md')) {
    Install-Marked $srcAbs $dest
    continue
  }
  if ($e.Src.EndsWith('/')) {
    # Directory: recurse and copy all files
    $srcDir = $srcAbs.TrimEnd('\','/')
    Get-ChildItem -Path $srcDir -Recurse -File | ForEach-Object {
      $relPath = $_.FullName.Substring($srcDir.Length).TrimStart('\','/')
      Copy-One $_.FullName (Join-Path $dest $relPath)
    }
  } else {
    Copy-One $srcAbs $dest
  }
}

# Wire the commit-msg hook. Never silently: a hook the user does not know about is
# worse than no hook.
$hook = Join-Path $Target '.githooks/commit-msg'
if (Test-Path $hook) {
  git -C $Target rev-parse --git-dir *> $null
  if ($LASTEXITCODE -ne 0) {
    Write-Host "note: $Target is not a git repo - commit-msg hook copied but not wired"
  } else {
    git -C $Target config commit.template .gitmessage
    if (Test-Path (Join-Path $Target '.pre-commit-config.yaml')) {
      Write-Host 'note: pre-commit detected - core.hooksPath NOT set (the two conflict).'
      Write-Host '      wire the hook through .pre-commit-config.yaml instead:'
      Write-Host '      docs/COMMIT_CONVENTION.md - Enforcement'
    } else {
      $existing = (git -C $Target config --local --get core.hooksPath 2>$null)
      if ($existing -and $existing -ne '.githooks') {
        Write-Host "note: core.hooksPath already set to '$existing' - left alone."
        Write-Host '      chain or move .githooks/commit-msg yourself; see docs/COMMIT_CONVENTION.md'
      } else {
        git -C $Target config core.hooksPath .githooks
        Write-Host 'configured core.hooksPath=.githooks (fix-attribution enforced)'
        Write-Host 'reminder: assign each story branch an arm before its first commit:'
        Write-Host '          .githooks/arm flip'
      }
    }
  }
}

Write-Host 'Done. Next: fill docs/TOOL_REGISTRY.md and docs/ARCHITECTURE.md marked sections.'
