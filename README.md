# AutoShift

Autonomous mobility protocol for tracking self-driving technology adoption, vehicle autonomy advancement, and next-generation transportation infrastructure development on the Stacks blockchain.

## Overview

AutoShift is a smart contract system built on Clarity that provides a decentralized registry and tracking mechanism for autonomous vehicles, technology providers, and infrastructure development. The protocol implements the SAE J3016 standard for vehicle autonomy levels, enabling transparent monitoring of the transition to fully autonomous transportation systems.

## Features

- **Vehicle Registry**: Comprehensive registration and tracking system for autonomous vehicles with ownership verification
- **Autonomy Level Management**: Support for SAE J3016 autonomy levels (Level 0 through Level 5)
- **Technology Provider Verification**: Registry and verification system for manufacturers and software companies
- **Infrastructure Tracking**: Monitoring of autonomous vehicle infrastructure deployment and status
- **Regional Adoption Metrics**: Aggregated statistics for autonomous vehicle adoption by geographic region
- **Autonomy History**: Complete audit trail of vehicle autonomy level upgrades and changes
- **Authorization System**: Role-based access control for operators and authorized entities
- **Mileage Tracking**: Autonomous driving distance monitoring for registered vehicles

## Technical Specifications

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Clarity Version**: 3
- **Contract Version**: 1.0.0
- **Standard**: SAE J3016 (Levels of Driving Automation)

### Autonomy Levels

The contract implements the SAE International J3016 standard:

- **Level 0**: No Automation
- **Level 1**: Driver Assistance
- **Level 2**: Partial Automation
- **Level 3**: Conditional Automation
- **Level 4**: High Automation
- **Level 5**: Full Automation

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for deployment and interaction

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd AutoShift
```

2. Navigate to the contract directory:
```bash
cd AutoShift_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract setup:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Register a Vehicle

Register a new autonomous vehicle with its initial autonomy level:

```clarity
(contract-call? .AutoShift register-vehicle
  "VIN123456789"
  "Tesla"
  "Model 3"
  u2)  ;; Level 2 autonomy
```

### Update Vehicle Autonomy Level

Upgrade a vehicle's autonomy level (e.g., through OTA software update):

```clarity
(contract-call? .AutoShift update-autonomy-level
  "VIN123456789"
  u3)  ;; Upgraded to Level 3
```

### Register Technology Provider

Register as a technology provider or manufacturer:

```clarity
(contract-call? .AutoShift register-tech-provider
  "Waymo LLC"
  "Manufacturer"
  u4)  ;; Certified for Level 4 autonomy
```

### Register Infrastructure Site

Register a charging station, V2X infrastructure, or autonomous vehicle service center:

```clarity
(contract-call? .AutoShift register-infrastructure
  "SITE-SF-001"
  "San Francisco, CA, USA"
  "Autonomous Vehicle Charging Station"
  u5)  ;; Supports Level 5 vehicles
```

### Query Vehicle Information

Retrieve details about a registered vehicle:

```clarity
(contract-call? .AutoShift get-vehicle "VIN123456789")
```

### Query Adoption Statistics

Get total number of registered vehicles:

```clarity
(contract-call? .AutoShift get-total-vehicles)
```

## Contract Functions Documentation

### Public Functions

#### Vehicle Management

**register-vehicle**
```clarity
(define-public (register-vehicle
    (vehicle-id (string-ascii 50))
    (manufacturer (string-ascii 100))
    (model (string-ascii 100))
    (autonomy-level uint))
  (response bool uint))
```
Registers a new autonomous vehicle in the system.

**update-autonomy-level**
```clarity
(define-public (update-autonomy-level
    (vehicle-id (string-ascii 50))
    (new-level uint))
  (response bool uint))
```
Updates the autonomy level of a registered vehicle. Only callable by vehicle owner or authorized entities.

**update-mileage**
```clarity
(define-public (update-mileage
    (vehicle-id (string-ascii 50))
    (miles uint))
  (response bool uint))
```
Updates the total miles driven for a vehicle. Requires ownership or authorization.

#### Technology Provider Management

**register-tech-provider**
```clarity
(define-public (register-tech-provider
    (name (string-ascii 100))
    (provider-type (string-ascii 50))
    (autonomy-level-certified uint))
  (response bool uint))
```
Registers a technology provider (manufacturer, software company, etc.).

**verify-tech-provider**
```clarity
(define-public (verify-tech-provider (provider-id principal))
  (response bool uint))
```
Verifies a technology provider. Only callable by contract owner.

#### Infrastructure Management

**register-infrastructure**
```clarity
(define-public (register-infrastructure
    (site-id (string-ascii 50))
    (location (string-ascii 200))
    (infrastructure-type (string-ascii 100))
    (autonomy-support-level uint))
  (response bool uint))
```
Registers a new infrastructure site for autonomous vehicles.

**update-infrastructure-status**
```clarity
(define-public (update-infrastructure-status
    (site-id (string-ascii 50))
    (new-status (string-ascii 20)))
  (response bool uint))
```
Updates the operational status of an infrastructure site.

#### Regional Metrics

**update-regional-metrics**
```clarity
(define-public (update-regional-metrics
    (region (string-ascii 100))
    (vehicle-count uint)
    (avg-level uint)
    (infra-count uint))
  (response bool uint))
```
Updates adoption metrics for a specific region. Requires authorization.

#### Authorization Management

**authorize-entity**
```clarity
(define-public (authorize-entity (entity principal) (role (string-ascii 50)))
  (response bool uint))
```
Grants authorization to an entity. Owner only.

**revoke-authorization**
```clarity
(define-public (revoke-authorization (entity principal))
  (response bool uint))
```
Revokes entity authorization. Owner only.

### Read-Only Functions

**get-vehicle**
```clarity
(define-read-only (get-vehicle (vehicle-id (string-ascii 50)))
  (optional vehicle-data))
```
Returns vehicle details by vehicle ID.

**get-tech-provider**
```clarity
(define-read-only (get-tech-provider (provider-id principal))
  (optional provider-data))
```
Returns technology provider details.

**get-infrastructure-site**
```clarity
(define-read-only (get-infrastructure-site (site-id (string-ascii 50)))
  (optional site-data))
```
Returns infrastructure site information.

**get-regional-adoption**
```clarity
(define-read-only (get-regional-adoption (region (string-ascii 100)))
  (optional adoption-data))
```
Returns adoption metrics for a region.

**get-autonomy-history**
```clarity
(define-read-only (get-autonomy-history (vehicle-id (string-ascii 50)) (timestamp uint))
  (optional history-data))
```
Returns historical autonomy level change data.

**get-total-vehicles**
```clarity
(define-read-only (get-total-vehicles)
  (response uint uint))
```
Returns total number of registered vehicles.

**get-total-infrastructure-sites**
```clarity
(define-read-only (get-total-infrastructure-sites)
  (response uint uint))
```
Returns total number of registered infrastructure sites.

**get-total-tech-providers**
```clarity
(define-read-only (get-total-tech-providers)
  (response uint uint))
```
Returns total number of registered technology providers.

**is-authorized**
```clarity
(define-read-only (is-authorized (entity principal))
  bool)
```
Checks if an entity has authorization privileges.

**get-contract-owner**
```clarity
(define-read-only (get-contract-owner)
  (response principal uint))
```
Returns the contract owner's principal.

## Deployment Guide

### Local Development (Devnet)

1. Start a local Clarinet console:
```bash
clarinet console
```

2. Deploy and interact with the contract in the REPL.

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on the [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml` with production parameters

2. Ensure thorough testing and security audits are complete

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Document the contract address for user interaction

## Security Notes

### Access Control

- **Owner Privileges**: The contract owner has exclusive rights to verify technology providers and manage entity authorizations
- **Authorization System**: Role-based access control ensures only authorized entities can update regional metrics
- **Ownership Validation**: Vehicle updates require either ownership or explicit authorization

### Input Validation

- All autonomy levels are validated against the SAE J3016 standard (0-5)
- Duplicate registrations are prevented through existence checks
- String inputs are bounded to prevent storage bloat

### Best Practices

1. **Private Key Security**: Never share your private keys or recovery phrases
2. **Testing**: Always test contract interactions on testnet before mainnet deployment
3. **Authorization Management**: Regularly review and audit authorized entities
4. **Data Verification**: Validate off-chain data before recording on-chain
5. **Upgrade Path**: Consider implementing contract upgrade mechanisms for future enhancements

### Known Limitations

- The contract does not implement token economics or incentive mechanisms
- Regional adoption metrics require manual updates by authorized entities
- Historical data queries are limited to specific timestamp lookups
- No built-in pagination for large data sets

## Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Requested entity not found
- `u102`: Entity already exists (duplicate registration)
- `u103`: Invalid autonomy level (must be 0-5)
- `u104`: Unauthorized access attempt
- `u105`: Invalid input parameters

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write comprehensive tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project's license information should be specified by the project maintainers.

## Resources

- [Stacks Documentation](https://docs.stacks.co/)
- [Clarity Language Reference](https://docs.stacks.co/clarity/overview)
- [Clarinet Documentation](https://github.com/hirosystems/clarinet)
- [SAE J3016 Standard](https://www.sae.org/standards/content/j3016_202104/)
- [Stacks Explorer](https://explorer.stacks.co/)

## Contact

For questions, issues, or contributions, please open an issue in the repository or contact the project maintainers.
