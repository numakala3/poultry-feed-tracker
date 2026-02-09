A blockchain-based solution for transparent tracking and management of poultry feed and supplement deliveries across the supply chain.

## Overview

This system enables farms, distributors, and feed manufacturers to coordinate deliveries with complete transparency. Every batch of feed is tracked from production through final delivery, ensuring accountability and quality control throughout the distribution process.

## Core Features

### Feed Batch Management
- Register new feed batches with detailed specifications
- Track feed type, quantity, nutritional composition
- Monitor production dates and expiration windows
- Maintain quality certifications and test results

### Delivery Tracking
- Create delivery orders with origin and destination details
- Real-time status updates from dispatch to completion
- Multi-stage verification at pickup, transit, and delivery points
- Tamper-proof delivery confirmation system

### Supplier & Farm Registration
- Onboard feed manufacturers and distributors
- Register poultry farms and their feed requirements
- Maintain reputation scores based on delivery performance
- Track historical delivery patterns

### Quality Assurance
- Record quality inspections at each stage
- Document storage conditions during transit
- Flag batches that fail quality checks
- Generate audit trails for regulatory compliance

### Payment Integration
- Escrow-based payment system
- Automatic release on successful delivery
- Dispute resolution mechanism
- Payment history tracking

## Smart Contract Functions

### Administrative
- `initialize-system`: Set up contract parameters
- `register-supplier`: Add new feed suppliers
- `register-farm`: Add poultry farm operators
- `update-supplier-status`: Manage supplier permissions

### Feed Management
- `create-feed-batch`: Register new feed production batch
- `update-batch-quality`: Record quality test results
- `mark-batch-expired`: Flag expired inventory
- `get-batch-details`: Retrieve batch information

### Delivery Operations
- `create-delivery-order`: Initiate new delivery
- `assign-delivery`: Link batch to delivery order
- `update-delivery-status`: Track delivery progress
- `confirm-delivery`: Final delivery confirmation
- `dispute-delivery`: Raise delivery issues

### Payment Handling
- `deposit-payment`: Escrow funds for delivery
- `release-payment`: Transfer funds on completion
- `process-refund`: Handle disputed deliveries

### Query Functions
- `get-supplier-info`: Retrieve supplier details
- `get-farm-info`: Retrieve farm details
- `get-delivery-status`: Check delivery progress
- `get-supplier-deliveries`: List supplier history
- `get-farm-deliveries`: List farm order history

## Data Structures

### Feed Batch
- Batch ID
- Supplier principal
- Feed type and specifications
- Quantity (in kilograms)
- Production timestamp
- Expiration timestamp
- Quality score
- Certification status

### Delivery Order
- Order ID
- Batch ID reference
- Origin supplier
- Destination farm
- Quantity ordered
- Status (pending, in-transit, delivered, disputed)
- Payment amount
- Timestamps for each stage

### User Profiles
- Principal address
- Entity type (supplier/farm)
- Registration timestamp
- Reputation score
- Total deliveries completed
- Active status

## Usage Examples

### Registering a Supplier
```clarity
(contract-call? .poultry-feed-tracker register-supplier 
    "Premium Feed Manufacturing Co" 
    "Industrial feed producer")
```

### Creating a Feed Batch
```clarity
(contract-call? .poultry-feed-tracker create-feed-batch
    "Starter Feed Mix"
    u5000
    u95
    "HACCP-Certified")
```

### Creating a Delivery Order
```clarity
(contract-call? .poultry-feed-tracker create-delivery-order
    u1
    'ST2FARM...
    u1000
    u500000)
```

### Confirming Delivery
```clarity
(contract-call? .poultry-feed-tracker confirm-delivery u1)
```

## Security Features

- Role-based access control
- Only registered entities can transact
- Delivery confirmations require farm signature
- Payments held in escrow until delivery
- Immutable audit trail of all transactions
- Time-based expiration checks

## Development Setup

### Prerequisites
- Clarinet CLI installed
- Node.js environment

### Installation
```bash
cd poultry-feed-tracker
npm install
```

### Testing
```bash
clarinet check
clarinet test
```

## Project Structure

```
poultry-feed-tracker/
├── contracts/
│   └── poultry-feed-tracker.clar
├── tests/
│   └── poultry-feed-tracker.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── commit-message.txt
│   ├── pr-title.txt
│   └── pr-description.md
├── Clarinet.toml
├── package.json
└── README.md
```

## Benefits

### For Feed Suppliers
- Transparent delivery verification
- Automated payment processing
- Reputation building through reliable service
- Reduced disputes

### For Poultry Farms
- Real-time tracking of feed deliveries
- Quality assurance guarantees
- Payment protection through escrow
- Simplified supplier management

### For the Industry
- Enhanced food safety compliance
- Reduced fraud and counterfeiting
- Streamlined supply chain coordination
- Data-driven decision making

## License

MIT License
