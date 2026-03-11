os_name      = "windows"
os_version   = "11"
os_arch      = "aarch64"
iso_url      = ".vm-cache/26100.1_PROFESSIONAL_ARM64_EN-US.ISO"
iso_checksum = "933fc6d0f81d3fd67f30c40ca7fe26591e1cc7ae7d38bcb0334150ce7e29f2fd"

shutdown_command = "shutdown /s /t 10 /f /d p:4:1 /c \"Packer Shutdown\""

uefi_boot            = true
hard_drive_interface = "nvme"
guest_additions_mode = "attach"

boot_nopause    = true
display_nopause = true
export_nopause = true

hypervisor = true
display_hardware_type = "virtio-ramfb"
boot_wait = "7s"
boot_command = [
    "<leftCtrl><leftAlt><del>",
    "<enter>",
    "<enter>"
]