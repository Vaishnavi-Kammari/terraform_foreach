# -----------------------------
# General settings
# -----------------------------

variable "resource_group_name" {
  description = "Name of the resource group where everything gets created"
  type        = string
  default     = "rg-3tier-demo"
}

variable "location" {
  description = "Azure region to deploy resources into"
  type        = string
  default     = "East US"
}

variable "tags" {
  description = "Common tags applied to every resource"
  type        = map(string)
  default = {
    environment = "demo"
    project     = "3tier-vnet-demo"
  }
}

# -----------------------------
# Networking (VNet + Subnets)
# -----------------------------

variable "vnet_name" {
  description = "Name of the virtual network"
  type        = string
  default     = "vnet-3tier"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network"
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

# A map of subnets - one entry per tier. The network module loops over
# this with for_each, so each key/value pair becomes its own subnet.
variable "subnets" {
  description = "Map of subnets to create inside the VNet"
  type = map(object({
    address_prefixes = list(string)
  }))
  default = {
    "Frontend" = {
      address_prefixes = ["10.0.1.0/24"]
    },
    "Application" = {
      address_prefixes = ["10.0.2.0/24"]
    },
    "Database" = {
      address_prefixes = ["10.0.3.0/24"]
    }
  }
}

# -----------------------------
# Virtual Machines
# -----------------------------

# A map of VMs. Each key is the VM name, each value tells us which
# subnet (by key from var.subnets) that VM's NIC should connect to.
# The vm module loops over this with for_each - same pattern as the
# subnets above, just one level up.
variable "vms" {
  description = "Map of VMs to create, each one pointing at a subnet key from var.subnets"
  type = map(object({
    subnet_key = string
  }))
  default = {
    "vm-frontend" = {
      subnet_key = "Frontend"
    },
    "vm-application" = {
      subnet_key = "Application"
    },
    "vm-database" = {
      subnet_key = "Database"
    }
  }
}

variable "vm_size" {
  description = "Size/SKU of the virtual machines"
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for the VMs"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password for the VMs (use a strong password, or switch to SSH keys)"
  type        = string
  sensitive   = true
}
