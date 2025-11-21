# CityFlow

A decentralized urbanization tracking protocol that mints synthetic tokens tied to global megacity expansion, smart infrastructure, and metropolitan development indices on the Stacks blockchain.

## Overview

CityFlow is a Clarity smart contract that tokenizes urban development by tracking metropolitan growth metrics and issuing fungible tokens representing city expansion. The protocol enables transparent monitoring of urbanization trends while creating a synthetic asset class linked to megacity development.

## Features

- **City Registration System**: Register and track global megacities with comprehensive development metrics
- **Synthetic Token Minting**: Issue CFLOW tokens tied to specific city development indices
- **Multi-Metric Tracking**: Monitor population, infrastructure index, expansion rate, and development index
- **Composite Development Scoring**: Calculate weighted development scores based on multiple urban metrics
- **Authorization System**: Role-based access control with contract owner and authorized operators
- **City Lifecycle Management**: Activate and deactivate cities to control token minting eligibility
- **Token Operations**: Standard fungible token operations including transfer, mint, and burn
- **Name-Based Lookup**: Retrieve city data by name or ID for efficient querying

## Technical Specifications

**Blockchain**: Stacks
**Language**: Clarity v3
**Token Standard**: SIP-010 Fungible Token
**Token Symbol**: CFLOW
**Token Decimals**: 6
**Contract Version**: 1.0.0

### Development Indices

Cities are tracked using the following metrics:

- **Infrastructure Index**: Scale of 0-1000 representing smart infrastructure development
- **Expansion Rate**: Percentage multiplied by 100 (e.g., 250 = 2.50% growth)
- **Development Index**: Scale of 0-1000 representing overall metropolitan development
- **Population**: Current city population count
- **Composite Score**: Weighted average (40% infrastructure, 30% development, 30% expansion)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16.0.0 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) (for mainnet deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CityFlow
```

2. Navigate to the contract directory:
```bash
cd CityFlow_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize the Contract

```clarity
(contract-call? .CityFlow initialize "CityFlow Token" "CFLOW")
```

### Register a New City

```clarity
(contract-call? .CityFlow register-city
    "Tokyo"           ;; City name
    u37400000         ;; Population: 37.4 million
    u850              ;; Infrastructure index: 850/1000
    u120              ;; Expansion rate: 1.20%
    u920              ;; Development index: 920/1000
)
```

### Update City Metrics

```clarity
(contract-call? .CityFlow update-city-metrics
    u1                ;; City ID
    u37500000         ;; Updated population
    u860              ;; Updated infrastructure index
    u125              ;; Updated expansion rate
    u925              ;; Updated development index
)
```

### Mint City Tokens

```clarity
(contract-call? .CityFlow mint-city-tokens
    u1                ;; City ID
    u1000000000000    ;; Amount (with 6 decimals)
)
```

### Transfer Tokens

```clarity
(contract-call? .CityFlow transfer
    u500000000000                          ;; Amount
    tx-sender                              ;; Sender
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; Recipient
    (some 0x01)                            ;; Optional memo
)
```

### Query City Information

```clarity
;; Get city info by ID
(contract-call? .CityFlow get-city-info u1)

;; Get city ID by name
(contract-call? .CityFlow get-city-id-by-name "Tokyo")

;; Get city development score
(contract-call? .CityFlow get-city-development-score u1)

;; Get city token supply
(contract-call? .CityFlow get-city-token-supply u1)
```

### Check Token Balance

```clarity
(contract-call? .CityFlow get-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

## Contract Functions Documentation

### Public Functions

#### `initialize`
Initializes the contract with token name and symbol. Can only be called once by the contract owner.

**Parameters:**
- `name` (string-ascii 32): Token name
- `symbol` (string-ascii 10): Token symbol

**Returns:** `(response bool uint)`

#### `register-city`
Registers a new city in the protocol with initial metrics.

**Parameters:**
- `name` (string-ascii 50): City name (must be unique)
- `population` (uint): Current population
- `infrastructure-index` (uint): Infrastructure score (0-1000)
- `expansion-rate` (uint): Growth rate percentage * 100
- `development-index` (uint): Development score (0-1000)

**Returns:** `(response uint uint)` - Returns city ID on success

**Authorization:** Owner or authorized operator

#### `update-city-metrics`
Updates the development metrics for an existing city.

**Parameters:**
- `city-id` (uint): City identifier
- `population` (uint): Updated population
- `infrastructure-index` (uint): Updated infrastructure score (0-1000)
- `expansion-rate` (uint): Updated growth rate
- `development-index` (uint): Updated development score (0-1000)

**Returns:** `(response bool uint)`

**Authorization:** Owner or authorized operator

#### `mint-city-tokens`
Mints new CFLOW tokens tied to a specific city's development.

**Parameters:**
- `city-id` (uint): City identifier
- `amount` (uint): Number of tokens to mint (with decimals)

**Returns:** `(response bool uint)`

**Authorization:** Owner or authorized operator
**Requirement:** City must be active

#### `transfer`
Transfers tokens from sender to recipient.

**Parameters:**
- `amount` (uint): Amount to transfer
- `sender` (principal): Sender address
- `recipient` (principal): Recipient address
- `memo` (optional buff 34): Optional transfer memo

**Returns:** `(response bool uint)`

#### `burn`
Burns tokens from the caller's balance.

**Parameters:**
- `amount` (uint): Amount to burn

**Returns:** `(response bool uint)`

#### `deactivate-city`
Deactivates a city, preventing new token minting.

**Parameters:**
- `city-id` (uint): City identifier

**Returns:** `(response bool uint)`

**Authorization:** Owner or authorized operator

#### `activate-city`
Reactivates a previously deactivated city.

**Parameters:**
- `city-id` (uint): City identifier

**Returns:** `(response bool uint)`

**Authorization:** Owner or authorized operator

#### `add-operator`
Grants operator privileges to an address.

**Parameters:**
- `operator` (principal): Address to authorize

**Returns:** `(response bool uint)`

**Authorization:** Owner only

#### `remove-operator`
Revokes operator privileges from an address.

**Parameters:**
- `operator` (principal): Address to deauthorize

**Returns:** `(response bool uint)`

**Authorization:** Owner only

#### `set-token-uri`
Sets the token URI for metadata.

**Parameters:**
- `uri` (string-utf8 256): Token URI

**Returns:** `(response bool uint)`

**Authorization:** Owner only

### Read-Only Functions

#### `get-name`
Returns the token name.

**Returns:** `(response (string-ascii 32) uint)`

#### `get-symbol`
Returns the token symbol.

**Returns:** `(response (string-ascii 10) uint)`

#### `get-decimals`
Returns the token decimals (always 6).

**Returns:** `(response uint uint)`

#### `get-balance`
Returns the token balance for an account.

**Parameters:**
- `account` (principal): Account address

**Returns:** `(response uint uint)`

#### `get-total-supply`
Returns the total token supply.

**Returns:** `(response uint uint)`

#### `get-token-uri`
Returns the token URI.

**Returns:** `(response (optional (string-utf8 256)) uint)`

#### `get-city-info`
Returns comprehensive information about a city.

**Parameters:**
- `city-id` (uint): City identifier

**Returns:** `(response (optional {city-data}) uint)`

#### `get-city-id-by-name`
Looks up a city ID by name.

**Parameters:**
- `name` (string-ascii 50): City name

**Returns:** `(response (optional {city-id: uint}) uint)`

#### `get-city-token-supply`
Returns the total tokens minted for a specific city.

**Parameters:**
- `city-id` (uint): City identifier

**Returns:** `(response (optional {supply: uint}) uint)`

#### `get-total-cities`
Returns the total number of registered cities.

**Returns:** `(response uint uint)`

#### `get-city-development-score`
Calculates the composite development score for a city using weighted metrics.

**Parameters:**
- `city-id` (uint): City identifier

**Returns:** `(response uint uint)`

**Formula:** (infrastructure * 40% + development * 30% + expansion * 30%)

#### `is-operator`
Checks if an address is an authorized operator.

**Parameters:**
- `operator` (principal): Address to check

**Returns:** `bool`

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Review and configure mainnet settings in `settings/Mainnet.toml`

2. Ensure you have sufficient STX tokens for deployment fees

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the deployment plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

6. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

### Post-Deployment Steps

1. Initialize the contract:
```bash
clarinet run initialize
```

2. Add authorized operators if needed:
```bash
clarinet run add-operator
```

3. Register initial cities:
```bash
clarinet run register-city
```

## Security Notes

### Access Control

- **Contract Owner**: The deploying address has permanent owner privileges
- **Authorized Operators**: Additional addresses can be granted operator privileges by the owner
- **Restricted Functions**: City registration, metric updates, and token minting require authorization
- **User Functions**: Token transfers and burns can be executed by any token holder

### Best Practices

1. **Operator Management**: Regularly audit authorized operators and revoke unused permissions
2. **Metric Validation**: Indices are capped at 1000; ensure data sources provide validated metrics
3. **City Deactivation**: Deactivate cities experiencing data quality issues or anomalies
4. **Amount Validation**: All token operations validate non-zero amounts
5. **Unique Names**: City names must be unique to prevent confusion

### Known Considerations

- City registration is permanent; names cannot be changed after registration
- Deactivated cities retain historical data but cannot mint new tokens
- Token minting is unrestricted by amount for authorized operators
- No built-in oracle integration; metrics must be updated manually by operators
- Contract owner privileges cannot be transferred after deployment

### Error Codes

- `u100`: Owner-only function called by non-owner
- `u101`: Unauthorized caller (not owner or operator)
- `u102`: Invalid amount (zero or negative)
- `u103`: City not found
- `u104`: City name already exists
- `u105`: Insufficient token balance
- `u106`: Invalid index value (exceeds 1000)

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

### Development Workflow

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Implement changes
5. Run test suite: `clarinet test`
6. Submit pull request with detailed description

## License

This project is provided as-is for educational and development purposes. Review and audit the code thoroughly before any production use.

## Support

For questions, issues, or feature requests, please open an issue in the repository.

---

**Disclaimer**: This smart contract handles financial operations. Always conduct thorough testing and security audits before deploying to mainnet. The developers are not responsible for any losses incurred through the use of this contract.
