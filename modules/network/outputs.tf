output "vnet_id" {
  description = "ID of the VNet"
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the VNet"
  value       = azurerm_virtual_network.this.name
}

# Map of subnet name -> subnet ID, handy for the VM module to pick from
output "subnet_ids" {
  description = "Map of subnet name to subnet ID"
  value       = { for name, subnet in azurerm_subnet.this : name => subnet.id }
}
