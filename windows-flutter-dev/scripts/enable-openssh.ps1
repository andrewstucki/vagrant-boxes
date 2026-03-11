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

Set-ExecutionPolicy Bypass -Scope Process -Force

Write-Host 'Installing chocolatey...'
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))

choco install rsync -y

Write-Host 'Enabling OpenSSH...'
Add-WindowsCapability -Online -Name OpenSSH.Server

Start-Service sshd
Set-Service -Name sshd -StartupType Automatic

# Install insecure Vagrant public key
Write-Host 'Installing Vagrant public key...'
$pub = (Invoke-WebRequest -UseBasicParsing "https://raw.githubusercontent.com/hashicorp/vagrant/main/keys/vagrant.pub").Content.Trim()

$sshDir = "C:\\Users\\vagrant\\.ssh"
$userAuthKeys = "$sshDir\\authorized_keys"
New-Item -ItemType Directory -Path $sshDir -Force | Out-Null
Set-Content -Path $userAuthKeys -Value $pub -NoNewline

# Required when user is in Administrators on Windows OpenSSH
$adminAuthKeys = "C:\\ProgramData\\ssh\\administrators_authorized_keys"
New-Item -ItemType Directory -Path "C:\\ProgramData\\ssh" -Force | Out-Null
Set-Content -Path $adminAuthKeys -Value $pub -NoNewline

# OpenSSH settings
$cfg = "C:\\ProgramData\\ssh\\sshd_config"
(Get-Content $cfg) `
    -replace '^[#\\s]*PubkeyAuthentication\\s+.*$', 'PubkeyAuthentication yes' `
    -replace '^[#\\s]*PasswordAuthentication\\s+.*$', 'PasswordAuthentication no' `
    | Set-Content $cfg

# ACLs
icacls $sshDir /inheritance:r | Out-Null
icacls $sshDir /grant "vagrant:(OI)(CI)F" "SYSTEM:(OI)(CI)F" | Out-Null

icacls $userAuthKeys /inheritance:r | Out-Null
icacls $userAuthKeys /grant "vagrant:F" "SYSTEM:F" | Out-Null

icacls $adminAuthKeys /inheritance:r | Out-Null
icacls $adminAuthKeys /grant "Administrators:F" "SYSTEM:F" | Out-Null

Restart-Service sshd
