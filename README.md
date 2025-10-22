# FoodTech - AgTech Supply Chain & Innovation Platform

A comprehensive blockchain-based platform for managing and tracking agricultural technology operations, including vertical farms, cellular agriculture, precision farming, and food supply chain transparency on the Stacks blockchain.

## Overview

FoodTech is a Clarity smart contract that enables transparent, immutable tracking of agricultural operations from farm registration through product distribution. The platform supports multiple farming methodologies and provides end-to-end supply chain visibility with certification management and operator authorization controls.

## Features

### Farm Management
- Register and manage multiple farm types (vertical, cellular, precision, traditional)
- Track farm metadata including location, size, and operational status
- Multi-operator authorization system for collaborative farm management
- Farm activation/deactivation controls

### Product Tracking
- Complete product lifecycle management from planting to distribution
- Environmental data recording (temperature, humidity, nutrients)
- Five-stage status tracking: Planted, Growing, Harvested, Processed, Distributed
- Product verification system for quality assurance
- Automated harvest date recording

### Supply Chain Transparency
- Immutable event logging for complete product traceability
- Track handler information and location data at each stage
- Timestamped events with detailed notes
- Support for unlimited events per product

### Certification System
- Issue and manage farm certifications (Organic, Non-GMO, etc.)
- Track certification issuers and expiration dates
- Link certifications to specific farms
- Certification status management

## Technical Specifications

### Blockchain
- **Platform**: Stacks Blockchain
- **Language**: Clarity 2.0
- **Epoch**: 2.5

### Contract Information
- **Name**: FoodTech
- **Version**: 1.0.0
- **Contract File**: `contracts/FoodTech.clar`

### Farm Types
- `FARM-TYPE-VERTICAL` (u1) - Vertical farming operations
- `FARM-TYPE-CELLULAR` (u2) - Cellular agriculture facilities
- `FARM-TYPE-PRECISION` (u3) - Precision farming operations
- `FARM-TYPE-TRADITIONAL` (u4) - Traditional farming methods

### Product Status Values
- `STATUS-PLANTED` (u1) - Initial planting stage
- `STATUS-GROWING` (u2) - Active growth period
- `STATUS-HARVESTED` (u3) - Harvested and collected
- `STATUS-PROCESSED` (u4) - Processing complete
- `STATUS-DISTRIBUTED` (u5) - In distribution

### Data Structures

#### Farm Registry
```clarity
{
  owner: principal,
  name: (string-ascii 100),
  farm-type: uint,
  location: (string-ascii 100),
  size-sqm: uint,
  registered-at: uint,
  active: bool,
  certifications: (list 10 uint)
}
```

#### Product Tracking
```clarity
{
  farm-id: uint,
  name: (string-ascii 50),
  quantity: uint,
  unit: (string-ascii 20),
  planted-date: uint,
  harvest-date: (optional uint),
  status: uint,
  temperature: (optional int),
  humidity: (optional uint),
  nutrients: (optional (string-ascii 100)),
  verified: bool
}
```

#### Certification
```clarity
{
  farm-id: uint,
  cert-type: (string-ascii 50),
  issuer: principal,
  issued-date: uint,
  expiry-date: uint,
  active: bool
}
```

#### Supply Chain Event
```clarity
{
  event-type: (string-ascii 50),
  timestamp: uint,
  location: (string-ascii 100),
  handler: principal,
  notes: (string-ascii 200)
}
```

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js 14+ (for development tools)
- Stacks wallet for deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd FoodTech
```

2. Navigate to the contract directory:
```bash
cd FoodTech_contract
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

### Register a Farm

```clarity
(contract-call? .FoodTech register-farm
  "Green Valley Vertical Farm"
  u1  ;; FARM-TYPE-VERTICAL
  "San Francisco, CA"
  u5000  ;; 5000 square meters
)
;; Returns: (ok u1) - Farm ID 1
```

### Add Farm Operator

```clarity
(contract-call? .FoodTech add-farm-operator
  u1  ;; farm-id
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM  ;; operator principal
)
;; Returns: (ok true)
```

### Register a Product

```clarity
(contract-call? .FoodTech register-product
  u1  ;; farm-id
  "Organic Tomatoes"
  u500  ;; quantity
  "kg"
  (some 22)  ;; temperature in Celsius
  (some u65)  ;; humidity percentage
  (some "NPK 5-10-5")  ;; nutrient formula
)
;; Returns: (ok u1) - Product ID 1
```

### Update Product Status

```clarity
(contract-call? .FoodTech update-product-status
  u1  ;; product-id
  u3  ;; STATUS-HARVESTED
)
;; Returns: (ok true)
;; Automatically records harvest-date
```

### Add Supply Chain Event

```clarity
(contract-call? .FoodTech add-supply-chain-event
  u1  ;; product-id
  "Quality Inspection"
  "Processing Facility A"
  "Passed all quality checks. Temperature maintained at 4C during transport."
)
;; Returns: (ok u1) - Event index 1
```

### Issue Certification

```clarity
(contract-call? .FoodTech issue-certification
  u1  ;; farm-id
  "USDA Organic"
  u525600  ;; expiry-date (block height approximately 1 year from now)
)
;; Returns: (ok u1) - Certification ID 1
```

### Verify Product

```clarity
(contract-call? .FoodTech verify-product u1)
;; Returns: (ok true)
;; Marks product as verified
```

### Query Farm Details

```clarity
(contract-call? .FoodTech get-farm u1)
;; Returns farm data including owner, type, location, size, etc.
```

### Query Product Details

```clarity
(contract-call? .FoodTech get-product u1)
;; Returns complete product information including status and environmental data
```

### Query Supply Chain Event

```clarity
(contract-call? .FoodTech get-supply-chain-event u1 u1)
;; Returns event details for product-id 1, event-index 1
```

### Check Operator Authorization

```clarity
(contract-call? .FoodTech is-farm-operator
  u1
  'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
)
;; Returns: true or false
```

## Contract Functions Documentation

### Public Functions

#### register-farm
Registers a new farm in the system.

**Parameters:**
- `name` (string-ascii 100): Farm name
- `farm-type` (uint): Type of farm (1-4)
- `location` (string-ascii 100): Physical location
- `size-sqm` (uint): Farm size in square meters

**Returns:** `(ok uint)` - New farm ID

**Errors:**
- `err-invalid-params` (u105): Invalid farm type or size

#### add-farm-operator
Authorizes an additional operator for a farm.

**Parameters:**
- `farm-id` (uint): Target farm ID
- `operator` (principal): Address to authorize

**Returns:** `(ok true)`

**Errors:**
- `err-not-found` (u101): Farm not found
- `err-owner-only` (u100): Caller is not farm owner

#### register-product
Registers a new product/batch for tracking.

**Parameters:**
- `farm-id` (uint): Associated farm ID
- `name` (string-ascii 50): Product name
- `quantity` (uint): Product quantity
- `unit` (string-ascii 20): Unit of measurement
- `temperature` (optional int): Storage temperature
- `humidity` (optional uint): Humidity level
- `nutrients` (optional string-ascii 100): Nutrient information

**Returns:** `(ok uint)` - New product ID

**Errors:**
- `err-not-found` (u101): Farm not found
- `err-unauthorized` (u103): Caller not authorized
- `err-invalid-status` (u104): Farm not active
- `err-invalid-params` (u105): Invalid quantity

#### update-product-status
Updates the lifecycle status of a product.

**Parameters:**
- `product-id` (uint): Target product ID
- `new-status` (uint): New status value (1-5)

**Returns:** `(ok true)`

**Errors:**
- `err-not-found` (u101): Product not found
- `err-unauthorized` (u103): Caller not authorized
- `err-invalid-status` (u104): Invalid status value

#### add-supply-chain-event
Records a supply chain event for a product.

**Parameters:**
- `product-id` (uint): Target product ID
- `event-type` (string-ascii 50): Type of event
- `location` (string-ascii 100): Event location
- `notes` (string-ascii 200): Additional details

**Returns:** `(ok uint)` - Event index

**Errors:**
- `err-not-found` (u101): Product not found

#### issue-certification
Issues a certification to a farm.

**Parameters:**
- `farm-id` (uint): Target farm ID
- `cert-type` (string-ascii 50): Certification type
- `expiry-date` (uint): Expiration block height

**Returns:** `(ok uint)` - Certification ID

**Errors:**
- `err-not-found` (u101): Farm not found
- `err-invalid-params` (u105): Expiry date in past

#### verify-product
Marks a product as quality-verified.

**Parameters:**
- `product-id` (uint): Target product ID

**Returns:** `(ok true)`

**Errors:**
- `err-not-found` (u101): Product not found
- `err-unauthorized` (u103): Caller not authorized

#### update-farm-status
Activates or deactivates a farm.

**Parameters:**
- `farm-id` (uint): Target farm ID
- `active` (bool): New active status

**Returns:** `(ok true)`

**Errors:**
- `err-not-found` (u101): Farm not found
- `err-owner-only` (u100): Caller is not farm owner

### Read-Only Functions

#### get-farm
Retrieves farm details.

**Parameters:**
- `farm-id` (uint): Farm ID to query

**Returns:** `(ok (optional farm-data))`

#### get-product
Retrieves product details.

**Parameters:**
- `product-id` (uint): Product ID to query

**Returns:** `(ok (optional product-data))`

#### get-certification
Retrieves certification details.

**Parameters:**
- `cert-id` (uint): Certification ID to query

**Returns:** `(ok (optional certification-data))`

#### get-supply-chain-event
Retrieves a specific supply chain event.

**Parameters:**
- `product-id` (uint): Product ID
- `event-index` (uint): Event index

**Returns:** `(ok (optional event-data))`

#### get-product-event-count
Gets the total number of events for a product.

**Parameters:**
- `product-id` (uint): Product ID to query

**Returns:** `(ok (optional {count: uint}))`

#### is-farm-operator
Checks if an address is an authorized operator.

**Parameters:**
- `farm-id` (uint): Farm ID
- `operator` (principal): Address to check

**Returns:** `bool`

#### get-farm-count
Returns the total number of registered farms.

**Returns:** `(ok uint)`

#### get-product-count
Returns the total number of registered products.

**Returns:** `(ok uint)`

#### get-certification-count
Returns the total number of issued certifications.

**Returns:** `(ok uint)`

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy contract:
```clarity
(contract-call? .FoodTech register-farm "Test Farm" u1 "Local" u1000)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply -p deployments/default.testnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and audit contract code thoroughly

2. Configure mainnet settings in `settings/Mainnet.toml`

3. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

4. Review the generated plan carefully

5. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/default.mainnet-plan.yaml
```

6. Verify contract deployment on Stacks Explorer

## Security Notes

### Access Control
- Farm registration is permissionless - any address can register a farm
- Only farm owners can add operators or update farm status
- Only authorized operators (owner or added operators) can register products and update their status
- Any address can issue certifications (consider implementing certifier authorization in production)
- Supply chain events can be added by any address (consider restricting to authorized parties)

### Best Practices
1. **Operator Management**: Carefully manage farm operator authorizations. Only add trusted addresses.
2. **Data Validation**: The contract validates farm types, status values, and basic parameters. Ensure client-side validation matches.
3. **Certification Verification**: Verify certification issuer credentials off-chain before trusting certifications.
4. **Immutability**: All data is immutable once written. Double-check information before submission.
5. **Block Height**: Timestamps use block height. Plan certification expiry dates accordingly (approximately 144 blocks per day).

### Known Limitations
- Certifications list per farm is limited to 10 entries
- String lengths are fixed (names: 100 chars, product names: 50 chars, etc.)
- No mechanism to revoke or transfer farm ownership
- No built-in payment or token functionality
- Supply chain events cannot be edited or deleted once added

### Recommended Enhancements for Production
1. Implement role-based access control for certification issuers
2. Add authorization checks for supply chain event creation
3. Implement farm ownership transfer functionality
4. Add data update mechanisms with proper authorization
5. Consider adding economic incentives for data integrity
6. Implement certification revocation mechanism
7. Add batch operations for efficiency
8. Consider implementing upgradability pattern

### Audit Recommendations
Before mainnet deployment:
- Complete professional smart contract audit
- Conduct thorough testing including edge cases
- Perform gas optimization analysis
- Review all access control mechanisms
- Test operator authorization flows
- Validate all error conditions
- Test with maximum data limits

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Operation requires farm owner privileges |
| u101 | err-not-found | Requested resource not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-unauthorized | Caller not authorized for operation |
| u104 | err-invalid-status | Invalid status value provided |
| u105 | err-invalid-params | Invalid parameters provided |

## Contributing

Contributions are welcome. Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass with `clarinet test`
5. Submit a pull request with detailed description

## License

This project's license should be specified by the project maintainers.

## Support

For issues, questions, or contributions, please open an issue in the repository.

## Disclaimer

This smart contract is provided as-is. Users should conduct their own security audits and testing before deploying to mainnet or using in production environments. The developers assume no liability for any losses incurred through the use of this contract.
