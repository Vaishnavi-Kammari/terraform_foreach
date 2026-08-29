output "resource_group_name" {
  description = "Name of the resource group"
  value       = azurerm_resource_group.rg.name
}

output "vnet_id" {
  description = "ID of the created VNet"
  value       = module.network.vnet_id
}

output "subnet_ids" {
  description = "Map of subnet name to subnet ID"
  value       = module.network.subnet_ids
}

output "vm_private_ips" {
  description = "Map of VM name to private IP address"
  value       = module.vm.vm_private_ips
}
