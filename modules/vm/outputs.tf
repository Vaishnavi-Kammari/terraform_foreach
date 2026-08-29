output "vm_ids" {
  description = "Map of VM name to VM ID"
  value       = { for name, vm in azurerm_linux_virtual_machine.this : name => vm.id }
}

output "vm_private_ips" {
  description = "Map of VM name to private IP address"
  value       = { for name, nic in azurerm_network_interface.this : name => nic.private_ip_address }
}
