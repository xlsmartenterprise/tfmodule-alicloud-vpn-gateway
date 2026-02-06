# tfmodule-alicloud-vpn-gateway

A Terraform module for creating and managing Alibaba Cloud VPN Gateway infrastructure with support for multiple customer gateways, dual-tunnel configurations, and BGP routing.

## Features

- **VPN Gateway Management**: Create or use existing VPN gateway instances
- **Multiple Customer Gateways**: Support for different customer gateways per tunnel
- **IPsec VPN Connections**: Secure site-to-site VPN with customizable IKE and IPsec parameters
- **Dual-Tunnel Configuration**: Active-active or active-standby tunnel setups
- **BGP Support**: Dynamic route propagation with BGP
- **High Availability**: Disaster recovery VSwitch configuration
- **Flexible Encryption**: Customizable algorithms and lifetimes
- **NAT Traversal & DPD**: Built-in support

## Usage

### Basic Example: Dual Tunnel with Different Customer Gateways
```hcl
module "vpn_gateway" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-vpn-gateway?ref=v1.0.0"

  # VPN Gateway Configuration
  vpn_name                     = "my-vpn-gateway"
  vpc_id                       = "vpc-xxxxxxxxxxxx"
  vswitch_id                   = "vsw-xxxxxxxxxxxx"
  disaster_recovery_vswitch_id = "vsw-yyyyyyyyyyyy"
  vpn_bandwidth                = 200
  vpn_enable_ipsec             = true
  vpn_charge_type              = "PostPaid"

  # Create 2 Customer Gateways
  customer_gateways = [
    {
      name       = "cgw-datacenter-1"
      ip_address = "203.0.113.10"
    },
    {
      name       = "cgw-datacenter-2"
      ip_address = "203.0.113.20"
    }
  ]

  # VPN Connection Configuration
  ipsec_connection_name = "my-vpn-connection"
  ipsec_local_subnet    = ["192.168.0.0/24"]
  ipsec_remote_subnet   = ["10.0.0.0/24", "10.1.0.0/24"]

  # Tunnel Configuration - Each uses different customer gateway
  tunnel_options_specification = [
    {
      role                   = "master"
      customer_gateway_index = 0  # Uses first customer gateway
      enable_nat_traversal   = true
      enable_dpd             = true
      
      tunnel_ike_config = [{
        ike_auth_alg = "sha256"
        ike_enc_alg  = "aes256"
        ike_version  = "ikev2"
        ike_mode     = "main"
        ike_lifetime = "86400"
        psk          = "your-pre-shared-key-1"
        ike_pfs      = "group14"
      }]
      
      tunnel_ipsec_config = [{
        ipsec_pfs      = "group14"
        ipsec_enc_alg  = "aes256"
        ipsec_auth_alg = "sha256"
        ipsec_lifetime = 3600
      }]
    },
    {
      role                   = "slave"
      customer_gateway_index = 1  # Uses second customer gateway
      enable_nat_traversal   = true
      enable_dpd             = true

      tunnel_ike_config = [{
        ike_auth_alg = "sha256"
        ike_enc_alg  = "aes256"
        ike_version  = "ikev2"
        ike_mode     = "main"
        ike_lifetime = "86400"
        psk          = "your-pre-shared-key-2"
        ike_pfs      = "group14"
      }]

      tunnel_ipsec_config = [{
        ipsec_pfs      = "group14"
        ipsec_enc_alg  = "aes256"
        ipsec_auth_alg = "sha256"
        ipsec_lifetime = 3600
      }]
    }
  ]
}
```

### Example with BGP Routing
```hcl
module "vpn_gateway_bgp" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-vpn-gateway?ref=v1.0.0"

  vpn_name         = "vpn-bgp-enabled"
  vpc_id           = "vpc-xxxxxxxxxxxx"
  vswitch_id       = "vsw-xxxxxxxxxxxx"
  vpn_bandwidth    = 200
  vpn_enable_ipsec = true

  customer_gateways = [
    {
      name       = "cgw-bgp-primary"
      ip_address = "203.0.113.30"
    },
    {
      name       = "cgw-bgp-secondary"
      ip_address = "203.0.113.40"
    }
  ]

  ipsec_connection_name = "vpn-bgp-connection"
  ipsec_local_subnet    = ["192.168.0.0/16"]
  ipsec_remote_subnet   = ["10.0.0.0/8"]
  enable_tunnels_bgp    = true

  tunnel_options_specification = [
    {
      role                   = "master"
      customer_gateway_index = 0
      enable_nat_traversal   = true
      enable_dpd             = true
      
      tunnel_ike_config = [{
        ike_auth_alg = "sha256"
        ike_enc_alg  = "aes256"
        ike_version  = "ikev2"
        ike_mode     = "main"
        ike_lifetime = "86400"
        psk          = "tunnel1-psk"
        ike_pfs      = "group14"
      }]
      
      tunnel_bgp_config = [{
        local_asn    = "65001"
        tunnel_cidr  = "169.254.10.0/30"
        local_bgp_ip = "169.254.10.1"
      }]
      
      tunnel_ipsec_config = [{
        ipsec_pfs      = "group14"
        ipsec_enc_alg  = "aes256"
        ipsec_auth_alg = "sha256"
        ipsec_lifetime = 3600
      }]
    },
    {
      role                   = "slave"
      customer_gateway_index = 1
      enable_nat_traversal   = true
      enable_dpd             = true
      
      tunnel_ike_config = [{
        ike_auth_alg = "sha256"
        ike_enc_alg  = "aes256"
        ike_version  = "ikev2"
        ike_mode     = "main"
        ike_lifetime = "86400"
        psk          = "tunnel2-psk"
        ike_pfs      = "group14"
      }]
      
      tunnel_bgp_config = [{
        local_asn    = "65001"
        tunnel_cidr  = "169.254.10.4/30"
        local_bgp_ip = "169.254.10.5"
      }]
      
      tunnel_ipsec_config = [{
        ipsec_pfs      = "group14"
        ipsec_enc_alg  = "aes256"
        ipsec_auth_alg = "sha256"
        ipsec_lifetime = 3600
      }]
    }
  ]
}
```

### Example with Existing Customer Gateways
```hcl
# Create customer gateways externally
resource "alicloud_vpn_customer_gateway" "external_cgw1" {
  customer_gateway_name = "external-cgw-1"
  ip_address            = "203.0.113.50"
}

resource "alicloud_vpn_customer_gateway" "external_cgw2" {
  customer_gateway_name = "external-cgw-2"
  ip_address            = "203.0.113.60"
}

module "vpn_gateway" {
  source = "github.com/xlsmartenterprise/tfmodule-alicloud-vpn-gateway?ref=v1.0.0"

  vpn_name         = "vpn-existing-cgw"
  vpc_id           = "vpc-xxxxxxxxxxxx"
  vswitch_id       = "vsw-xxxxxxxxxxxx"
  vpn_bandwidth    = 200
  vpn_enable_ipsec = true

  # Don't create new customer gateways
  customer_gateways = []

  ipsec_connection_name = "vpn-connection"
  ipsec_local_subnet    = ["192.168.0.0/24"]
  ipsec_remote_subnet   = ["10.0.0.0/24"]

  tunnel_options_specification = [
    {
      role                = "master"
      customer_gateway_id = alicloud_vpn_customer_gateway.external_cgw1.id
      enable_nat_traversal = true
      enable_dpd           = true
      
      tunnel_ike_config = [{
        ike_auth_alg = "sha256"
        ike_enc_alg  = "aes256"
        ike_version  = "ikev2"
        ike_mode     = "main"
        ike_lifetime = "86400"
        psk          = "external-psk-1"
        ike_pfs      = "group14"
      }]
      
      tunnel_ipsec_config = [{
        ipsec_pfs      = "group14"
        ipsec_enc_alg  = "aes256"
        ipsec_auth_alg = "sha256"
        ipsec_lifetime = 3600
      }]
    },
    {
      role                = "slave"
      customer_gateway_id = alicloud_vpn_customer_gateway.external_cgw2.id
      enable_nat_traversal = true
      enable_dpd           = true

      tunnel_ike_config = [{
        ike_auth_alg = "sha256"
        ike_enc_alg  = "aes256"
        ike_version  = "ikev2"
        ike_mode     = "main"
        ike_lifetime = "86400"
        psk          = "external-psk-2"
        ike_pfs      = "group14"
      }]

      tunnel_ipsec_config = [{
        ipsec_pfs      = "group14"
        ipsec_enc_alg  = "aes256"
        ipsec_auth_alg = "sha256"
        ipsec_lifetime = 3600
      }]
    }
  ]
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| create_vpn_gateway | Whether to create VPN gateway | `bool` | `true` | no |
| existing_vpn_gateway_id | The existing VPN gateway ID | `string` | `null` | no |
| vpn_name | Name of the VPN gateway | `string` | `""` | no |
| vpc_id | The VPC ID where VPN gateway belongs | `string` | `""` | no |
| vswitch_id | The ID of the VSwitch to which the VPN gateway is attached | `string` | `null` | no |
| disaster_recovery_vswitch_id | The ID of the backup VSwitch for disaster recovery | `string` | `null` | no |
| vpn_bandwidth | Bandwidth in Mbps. Valid values: 5, 10, 20, 50, 100, 200, 500, 1000 | `number` | n/a | yes |
| vpn_enable_ipsec | Enable or disable IPSec VPN | `bool` | n/a | yes |
| vpn_charge_type | Payment type: PostPaid or PrePaid | `string` | `"PostPaid"` | no |
| customer_gateways | List of customer gateway configurations | `list(object)` | `[]` | no |
| ipsec_connection_name | The name of the IPsec connection | `string` | `""` | no |
| ipsec_local_subnet | CIDR blocks of the VPC | `list(string)` | `[]` | no |
| ipsec_remote_subnet | CIDR blocks of the remote data center | `list(string)` | `[]` | no |
| ipsec_effect_immediately | Whether to renegotiate IPsec tunnel immediately | `bool` | `false` | no |
| enable_tunnels_bgp | Whether to enable BGP for the tunnels | `bool` | `null` | no |
| tunnel_options_specification | Tunnel configuration with customer_gateway_id or customer_gateway_index | `list(object)` | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| vpn_gateway_id | The ID of VPN gateway instance |
| vpn_customer_gateway_ids | The list of customer gateway IDs |
| vpn_customer_gateway_map | Map of customer gateway index to ID |
| vpn_customer_gateway_details | Detailed information about customer gateways |
| vpn_connection_id | The ID of VPN connection |
| internet_ip | The public IP address of the primary VPN gateway |
| disaster_recovery_internet_ip | The public IP address of the disaster recovery VPN gateway |

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| alicloud | >= 1.120.0 |


## Changelog
See [CHANGELOG.md](./CHANGELOG.md) for version history and changes.