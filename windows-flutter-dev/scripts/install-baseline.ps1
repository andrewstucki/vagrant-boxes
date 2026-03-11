Set-StrictMode -Version Latest
$ProgressPreference = 'SilentlyContinue'
$ErrorActionPreference = 'Stop'
trap {
    Write-Host
    Write-Host "ERROR: $_"
    ($_.ScriptStackTrace -split '\r?\n') -replace '^(.*)$','ERROR: $1' | Write-Host
    ($_.Exception.ToString() -split '\r?\n') -replace '^(.*)$','ERROR EXCEPTION: $1' | Write-Host
    Write-Host
    Write-Host 'Sleeping for 60m to give you time to look around the virtual machine before self-destruction...'
    Start-Sleep -Seconds (60*60)
    Exit 1
}

# ── Baseline for Mounts -------------───────────────────────────────────

# Visual Studio Build Tools 2022 with workloads for C++ and .NET desktop development
Write-Host 'Installing Visual Studio Build Tools...'
choco install visualstudio2022buildtools --verbose --package-parameters "--add Microsoft.VisualStudio.Workload.ManagedDesktopBuildTools --add Microsoft.VisualStudio.Workload.VCTools --includeRecommended" -y

# WiX Toolset
Write-Host 'Installing WiX Toolset...'
choco install wixtoolset --verbose-y

# ── Languages & Runtimes ───────────────────────────────────────────────

# Go
Write-Host 'Installing Go...'
choco install golang --verbose -y

# Python 3
Write-Host 'Installing Python 3...'
choco install python3 --verbose -y

# Flutter
Write-Host 'Installing Flutter...'
choco install flutter --verbose -y

# ── Unix Shell & Core Tools ────────────────────────────────────────────

# MSYS2 (provides bash, make, tar, and common Unix utilities)
Write-Host 'Installing MSYS2...'
choco install msys2 --verbose -y

# Git
Write-Host 'Installing Git...'
choco install git --verbose -y

# Task runner (go-task)
Write-Host 'Installing Task runner...'
choco install go-task --verbose -y

# ── Utilities ──────────────────────────────────────────────────────────

# jq (JSON processing)
Write-Host 'Installing jq...'
choco install jq --verbose -y

# 7-Zip (archive utility)
Write-Host 'Installing 7-Zip...'
choco install 7zip --verbose -y