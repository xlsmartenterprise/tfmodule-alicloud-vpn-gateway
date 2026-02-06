# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2026-02-06

### Added

- Initial release of the Alibaba Cloud VPN Gateway Terraform module
- Support for creating and managing VPN Gateway instances
- **Multiple Customer Gateway support** - each tunnel can use different customer gateway
- IPsec VPN connection configuration with customizable parameters
- Dual-tunnel configuration support for high availability
- Two methods for customer gateway assignment:
  - `customer_gateway_index`: Reference by index from customer_gateways list
  - `customer_gateway_id`: Reference existing customer gateway ID
- BGP routing support for dynamic route propagation
- IKE phase-1 negotiation configuration options
- IPsec phase-2 negotiation configuration options
- NAT traversal support for VPN connections behind NAT devices
- Dead Peer Detection (DPD) support for tunnel health monitoring
- Disaster recovery VSwitch configuration for high availability
- Flexible bandwidth options (5, 10, 20, 50, 100, 200, 500, 1000 Mbps)
- Support for both PostPaid and PrePaid payment types
- Ability to use existing VPN Gateway instances
- Comprehensive outputs including customer gateway map and details