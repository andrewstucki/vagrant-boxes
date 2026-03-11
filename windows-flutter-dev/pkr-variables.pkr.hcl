# General variables
variable "os_name" {
  type        = string
  description = "OS brand name"
}

variable "os_version" {
  type        = string
  description = "OS version number"
}

variable "os_arch" {
  type = string
  validation {
    condition     = var.os_arch == "x86_64" || var.os_arch == "aarch64"
    error_message = "The OS architecture type should be either x86_64 or aarch64."
  }
  description = "OS architecture type, x86_64 or aarch64"
}

variable "os_icon" {
  type        = string
  default     = null
  description = "OS icon name"
}

variable "keep_registered" {
  type    = bool
  default = true
}

variable "boot_command" {
  type        = list(string)
  default     = null
  description = "Commands to pass to gui session to initiate automated install"
}

variable "boot_wait" {
  type    = string
  default = null
}

variable "cd_files" {
  type    = list(string)
  default = null
}

variable "display_hardware_type" {
  type    = string
  default = null
}

variable "iso_checksum" {
  type        = string
  default     = null
  description = "ISO download checksum"
}

variable "iso_url" {
  type        = string
  default     = null
  description = "ISO download url"
}

variable "memory" {
  type    = number
  default = 4096
}

variable "output_directory" {
  type    = string
  default = null
}

variable "shutdown_command" {
  type = string
}

variable "winrm_password" {
  type    = string
  default = "vagrant"
}

variable "winrm_timeout" {
  type    = string
  default = "60m"
}

variable "winrm_username" {
  type    = string
  default = "vagrant"
}

variable "uefi_boot" {
  type    = bool
  default = true
}

variable "hypervisor" {
  type    = bool
  default = true
}

variable "disable_vnc" {
  type    = bool
  default = false
}

variable "hard_drive_interface" {
  type    = string
  default = "virtio"
}

variable "iso_interface" {
  type    = string
  default = "usb"
}

variable "guest_additions_mode" {
  type    = string
  default = null
}

variable "scripts" {
  type    = list(string)
  default = null
}

variable "display_nopause" {
  type    = bool
  default = false
}

variable "boot_nopause" {
  type    = bool
  default = false
}

variable "export_nopause" {
  type    = bool
  default = false
}