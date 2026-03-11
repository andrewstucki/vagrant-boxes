packer {
  required_plugins {
    utm = {
      version = ">=v0.0.2"
      source  = "github.com/naveenrajm7/utm"
    }
  }
}

locals {
  scripts = var.scripts == null ? [
    "${path.root}/scripts/provision.ps1",
    "${path.root}/scripts/configure-power.ps1",
    "${path.root}/scripts/disable-windows-uac.ps1",
    "${path.root}/scripts/disable-system-restore.ps1",
    "${path.root}/scripts/disable-screensaver.ps1",
    "${path.root}/scripts/ui-tweaks.ps1",
    "${path.root}/scripts/disable-windows-updates.ps1",
    "${path.root}/scripts/disable-windows-defender.ps1",
    "${path.root}/scripts/remove-one-drive-and-teams.ps1",
    "${path.root}/scripts/remove-apps.ps1",
    "${path.root}/scripts/enable-remote-desktop.ps1",
    "${path.root}/scripts/enable-file-sharing.ps1",
    "${path.root}/scripts/enable-openssh.ps1",
    "${path.root}/scripts/install-baseline.ps1",
    "${path.root}/scripts/eject-media.ps1"
  ] : var.scripts

  box_output = "${path.root}/../builds/${var.os_name}-${var.os_version}-${var.os_arch}.box"
}

build {
  sources = ["source.utm-iso.vm"]

  provisioner "windows-restart" {
  }

  provisioner "powershell" {
    elevated_password = "vagrant"
    elevated_user     = "vagrant"
    scripts           = local.scripts
  }

  provisioner "windows-restart" {
  }

  provisioner "powershell" {
    elevated_password = "vagrant"
    elevated_user     = "vagrant"
    scripts = [
      "${path.root}/scripts/cleanup.ps1",
      "${path.root}/scripts/optimize.ps1"
    ]
  }

  provisioner "windows-restart" {
  }

  post-processor "utm-vagrant" {
    compression_level    = 9
    output               = local.box_output
    vagrantfile_template = "${path.root}/vagrantfile-windows.template"
    architecture         = "${var.os_arch == "x86_64" ? "amd64" : var.os_arch == "aarch64" ? "arm64" : var.os_arch}"
  }

  post-processor "artifice" {
    files = [local.box_output]
  }

  post-processor "checksum" {
    checksum_types = ["sha512"]
    output         = "packer_{{.BuildName}}_{{.ChecksumType}}.checksum"
  }
}