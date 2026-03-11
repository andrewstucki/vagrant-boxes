locals {
  guest_additions_mode = var.guest_additions_mode == null ? "attach" : var.guest_additions_mode
  default_boot_wait    = var.boot_wait == null ? "60s" : var.boot_wait

  cd_files = var.cd_files == null ? ["${path.root}/autounattend.xml"] : var.cd_files
}

source "utm-iso" "vm" {
  vm_name              = "${var.os_name}-${var.os_version}-${var.os_arch}-${formatdate("YYYY-MM-DD_hhmmss_ZZZ", timestamp())}"
  vm_arch              = "${var.os_arch}"
  vm_backend           = "qemu"
  vm_icon              = var.os_icon
  uefi_boot            = var.uefi_boot
  hypervisor           = var.hypervisor
  hard_drive_interface = var.hard_drive_interface
  iso_interface        = var.iso_interface

  iso_url      = var.iso_url
  iso_checksum = var.iso_checksum

  memory = var.memory

  display_hardware_type = var.display_hardware_type

  boot_command = var.boot_command
  boot_wait    = local.default_boot_wait

  communicator         = "winrm"
  cd_files             = local.cd_files
  guest_additions_mode = local.guest_additions_mode

  winrm_password = var.winrm_password
  winrm_timeout  = var.winrm_timeout
  winrm_username = var.winrm_username

  disable_vnc = var.disable_vnc

  shutdown_command = var.shutdown_command
  keep_registered  = var.keep_registered

  # Skip the pause steps during build
  display_nopause = var.display_nopause
  boot_nopause    = var.boot_nopause
  export_nopause  = var.export_nopause

  output_directory = var.output_directory
}