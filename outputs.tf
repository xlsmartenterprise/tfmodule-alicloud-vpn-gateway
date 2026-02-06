output "vpn_gateway_id" {
  description = "The ID of VPN gateway instance."
  value       = local.vpn_gateway_id
}

output "vpn_customer_gateway_ids" {
  description = "The list of customer gateway IDs."
  value       = alicloud_vpn_customer_gateway.vpncgw[*].id
}

output "vpn_customer_gateway_map" {
  description = "Map of customer gateway index to ID for easy reference."
  value       = local.customer_gateway_map
}

output "vpn_customer_gateway_details" {
  description = "Detailed information about customer gateways."
  value = [
    for idx, cgw in alicloud_vpn_customer_gateway.vpncgw : {
      index      = idx
      id         = cgw.id
      name       = cgw.customer_gateway_name
      ip_address = cgw.ip_address
    }
  ]
}

output "vpn_connection_id" {
  description = "The ID of VPN connection."
  value       = alicloud_vpn_connection.connection[*].id
}

output "internet_ip" {
  description = "The public IP address of the primary VPN gateway."
  value       = var.create_vpn_gateway ? alicloud_vpn_gateway.vpngw[0].internet_ip : null
}

output "disaster_recovery_internet_ip" {
  description = "The public IP address of the disaster recovery VPN gateway."
  value       = var.create_vpn_gateway ? alicloud_vpn_gateway.vpngw[0].disaster_recovery_internet_ip : null
}
