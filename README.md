# Livestock Traceability System

## Overview

The Livestock Traceability System is a blockchain-based platform that provides comprehensive animal tracking from farm to processing. It enables monitoring of livestock identity, health records, movement history, slaughter compliance verification, and food safety assurance throughout the supply chain.

## Purpose

This system addresses the critical need for transparency and accountability in the livestock industry by:

- **Animal Identity Tracking**: Unique identification for each animal in the system
- **Health Record Management**: Complete medical history and treatment documentation
- **Movement Monitoring**: Track animal transfers between locations and owners
- **Slaughter Compliance**: Verification of proper processing procedures
- **Food Safety**: End-to-end traceability for consumer protection

## Key Features

### Animal Registration
- Register new animals with unique identifiers
- Record breed, birth date, and origin information
- Link animals to their current owner/facility

### Health Management
- Document veterinary treatments and medications
- Track vaccination records
- Monitor disease incidents and quarantine status
- Maintain comprehensive health history

### Movement Tracking
- Record transfers between farms, markets, and processing facilities
- Document transportation details and conditions
- Verify ownership changes
- Create immutable movement audit trail

### Slaughter & Processing
- Record processing facility information
- Verify compliance with safety regulations
- Link processed products to source animals
- Enable recall capabilities if needed

### Query & Verification
- Look up complete animal history by ID
- Verify current ownership and location
- Check health and treatment records
- Confirm compliance status

## Smart Contract: livestock-tracker

The `livestock-tracker` contract implements the core functionality:

- Animal registration and identity management
- Health record creation and updates
- Movement event logging
- Slaughter compliance verification
- Data retrieval and verification functions

## Benefits

**For Farmers:**
- Proven animal health history
- Simplified record-keeping
- Enhanced market value for quality animals

**For Processors:**
- Verified source and compliance
- Risk management
- Quality assurance

**For Consumers:**
- Food safety confidence
- Source transparency
- Quick recall response if needed

**For Regulators:**
- Efficient compliance monitoring
- Disease outbreak tracking
- Data-driven policy decisions

## Technology Stack

- **Blockchain Platform**: Stacks
- **Smart Contract Language**: Clarity
- **Development Tool**: Clarinet

## Use Cases

1. **Disease Outbreak Response**: Quickly identify and isolate affected animals
2. **Quality Certification**: Verify organic, grass-fed, or other claims
3. **Supply Chain Optimization**: Analyze movement patterns and efficiency
4. **Consumer Transparency**: Scan product codes to view full animal history
5. **Insurance Claims**: Documented proof for livestock insurance

## Getting Started

### Prerequisites
- Clarinet installed
- Node.js (for testing)
- Git

### Installation

```bash
# Clone the repository
git clone https://github.com/adefunkebolanle92/Livestock-traceability-system.git

# Navigate to project directory
cd Livestock-traceability-system

# Check contract syntax
clarinet check

# Run tests
npm test
```

## Contract Development

The smart contract is written in Clarity and provides the following main functions:

- `register-animal`: Add new animal to the system
- `record-health-event`: Document veterinary treatment
- `record-movement`: Log animal transfer
- `record-slaughter`: Mark animal as processed
- `get-animal-info`: Retrieve complete animal data
- `verify-compliance`: Check regulatory compliance status

## Testing

```bash
# Run all tests
clarinet test

# Check contract
clarinet check
```

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- All tests pass
- Documentation is updated

## License

MIT License

## Contact

For questions or support, please open an issue on GitHub.

## Roadmap

- [ ] Integration with IoT tracking devices
- [ ] Mobile app for farmers
- [ ] API for food retailers
- [ ] Multi-language support
- [ ] Advanced analytics dashboard
