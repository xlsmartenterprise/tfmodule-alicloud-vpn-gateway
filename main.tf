locals {
  vpn_gateway_id = var.create_vpn_gateway ? alicloud_vpn_gateway.vpngw[0].id : var.existing_vpn_gateway_id

  # Create a map of customer gateway IDs for easy lookup by index
  customer_gateway_map = {
    for idx, cgw in alicloud_vpn_customer_gateway.vpncgw : idx => cgw.id
  }

  # Determine if we should create VPN connection
  should_create_connection = length(var.tunnel_options_specification) > 0
}

# Create a new VPN gateway instance
resource "alicloud_vpn_gateway" "vpngw" {
  count                        = var.create_vpn_gateway ? 1 : 0
  vpn_gateway_name             = var.vpn_name
  vpc_id                       = var.vpc_id
  vswitch_id                   = var.vswitch_id
  disaster_recovery_vswitch_id = var.disaster_recovery_vswitch_id
  bandwidth                    = var.vpn_bandwidth
  enable_ipsec                 = var.vpn_enable_ipsec
  payment_type                 = var.vpn_charge_type
}

# Create multiple customer gateways
resource "alicloud_vpn_customer_gateway" "vpncgw" {
  count                 = length(var.customer_gateways)
  customer_gateway_name = var.customer_gateways[count.index].name
  ip_address            = var.customer_gateways[count.index].ip_address
}

# Create a new VPN connection with flexible customer gateway assignment
resource "alicloud_vpn_connection" "connection" {
  count               = local.should_create_connection ? 1 : 0
  vpn_connection_name = var.ipsec_connection_name
  vpn_gateway_id      = local.vpn_gateway_id
  local_subnet        = var.ipsec_local_subnet
  remote_subnet       = var.ipsec_remote_subnet
  effect_immediately  = var.ipsec_effect_immediately
  enable_tunnels_bgp  = var.enable_tunnels_bgp

  dynamic "tunnel_options_specification" {
    for_each = var.tunnel_options_specification
    content {
      role   = tunnel_options_specification.value.role
      status = tunnel_options_specification.value.status

      # Customer gateway assignment:
      # 1. Use explicit customer_gateway_id if provided (for existing CGW)
      # 2. Use customer_gateway_index to lookup from customer_gateways list
      customer_gateway_id = (
        tunnel_options_specification.value.customer_gateway_id != null
        ? tunnel_options_specification.value.customer_gateway_id
        : local.customer_gateway_map[tunnel_options_specification.value.customer_gateway_index]
      )

      enable_nat_traversal = tunnel_options_specification.value.enable_nat_traversal
      enable_dpd           = tunnel_options_specification.value.enable_dpd

      dynamic "tunnel_ike_config" {
        for_each = tunnel_options_specification.value.tunnel_ike_config
        content {
          ike_auth_alg = tunnel_ike_config.value.ike_auth_alg
          local_id     = tunnel_ike_config.value.local_id
          remote_id    = tunnel_ike_config.value.remote_id
          ike_version  = tunnel_ike_config.value.ike_version
          ike_mode     = tunnel_ike_config.value.ike_mode
          ike_lifetime = tunnel_ike_config.value.ike_lifetime
          psk          = tunnel_ike_config.value.psk
          ike_pfs      = tunnel_ike_config.value.ike_pfs
          ike_enc_alg  = tunnel_ike_config.value.ike_enc_alg
        }
      }

      dynamic "tunnel_bgp_config" {
        for_each = tunnel_options_specification.value.tunnel_bgp_config
        content {
          local_asn    = tunnel_bgp_config.value.local_asn
          tunnel_cidr  = tunnel_bgp_config.value.tunnel_cidr
          local_bgp_ip = tunnel_bgp_config.value.local_bgp_ip
        }
      }

      dynamic "tunnel_ipsec_config" {
        for_each = tunnel_options_specification.value.tunnel_ipsec_config
        content {
          ipsec_pfs      = tunnel_ipsec_config.value.ipsec_pfs
          ipsec_enc_alg  = tunnel_ipsec_config.value.ipsec_enc_alg
          ipsec_auth_alg = tunnel_ipsec_config.value.ipsec_auth_alg
          ipsec_lifetime = tunnel_ipsec_config.value.ipsec_lifetime
        }
      }
    }
  }
}
