## Overview

EcoMark is a blockchain-based certification system for sustainable goods built on the Stacks blockchain using Clarity smart contracts. It enables transparent, immutable eco-labelling of products with decentralized verification and certification management.

## Features

### Core Functionality
- **Product Registration**: Companies can register their products with detailed sustainability information
- **Eco-Certification**: Authorized certifiers can issue eco-labels for products meeting sustainability standards
- **Certification Verification**: Anyone can verify the authenticity and validity of eco-certifications
- **Certifier Management**: Admin controls for managing authorized certifiers
- **Transparent Tracking**: All certifications are immutably recorded on-chain

### Certification Levels
- **Bronze**: Basic sustainability compliance (Score: 1-3)
- **Silver**: Enhanced environmental practices (Score: 4-6)  
- **Gold**: Exceptional sustainability leadership (Score: 7-8)
- **Platinum**: Industry-leading eco-innovation (Score: 9-10)

### Data Structure
Each product certification includes:
- Product details (name, description, category)
- Company information
- Certification level and sustainability score
- Issue and expiry dates
- Certifying authority
- Verification status

## Smart Contract Architecture

The EcoMark system consists of a single comprehensive smart contract that manages:

1. **Product Registry**: Maps for storing product information and certifications
2. **Certifier Management**: Authorization system for eco-certifiers
3. **Certification Lifecycle**: Issuance, renewal, and revocation of certifications
4. **Access Controls**: Admin and certifier permission management
5. **Query Functions**: Public read functions for verification

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Basic understanding of Clarity smart contracts

### Installation
```bash
git clone <repository-url>
cd EcoMark
clarinet check
```

### Testing
```bash
clarinet test
```

## Usage

### For Product Manufacturers
1. Register your product with sustainability details
2. Apply for eco-certification through authorized certifiers
3. Display earned certifications to customers

### For Certifiers
1. Get authorized by the system admin
2. Review product applications
3. Issue certifications based on sustainability criteria

### For Consumers
1. Verify product certifications using product ID
2. Check certification validity and details
3. Make informed sustainable purchasing decisions

## Contract Functions

### Administrative Functions
- `set-admin`: Transfer admin privileges
- `add-certifier`: Authorize new certifiers
- `remove-certifier`: Revoke certifier authorization

### Certifier Functions
- `register-product`: Add new products to the registry
- `issue-certification`: Grant eco-labels to qualified products
- `renew-certification`: Extend certification validity
- `revoke-certification`: Remove invalid certifications

### Public Query Functions
- `get-product-info`: Retrieve product details
- `get-certification`: Get certification information
- `verify-certification`: Check certification validity
- `is-certifier`: Verify certifier authorization

## Security Features

- **Admin Controls**: Centralized management of certifier authorization
- **Expiry Management**: Time-limited certifications requiring renewal
- **Revocation System**: Ability to invalidate fraudulent certifications
- **Immutable Records**: Blockchain-based certification history

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Size**: 200+ lines
- **Data Storage**: On-chain maps and variables
- **Access Control**: Role-based permissions

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly with `clarinet check` and `clarinet test`
5. Submit a pull request

## License

This project is open-source and available under the MIT License.

## Support

For questions and support, please open an issue in the GitHub repository.

---

*EcoMark: Empowering sustainable choices through transparent certification*