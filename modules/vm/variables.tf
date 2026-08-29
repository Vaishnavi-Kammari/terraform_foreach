variable "resource_group_name" {
  description = "Resource group to create the VMs in"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "vms" {
  description = "Map of VMs to create, each pointing at a subnet key"
  type = map(object({
    subnet_key = string
  }))
}

variable "vm_size" {
  description = "VM size/SKU"
  type        = string
}

variable "admin_username" {
  description = "Admin username for the VMs"
  type        = string
}

variable "admin_password" {
  description = "Admin password for the VMs"
  type        = string
  sensitive   = true
}

variable "subnet_ids" {
  description = "Map of subnet name to subnet ID, coming from the network module"
  type        = map(string)
}

variable "tags" {
  description = "Tags to apply to VM resources"
  type        = map(string)
  default     = {}
}
