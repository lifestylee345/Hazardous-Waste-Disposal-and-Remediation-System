# Hazardous Waste Disposal and Remediation System

A comprehensive blockchain-based system for managing hazardous waste disposal, transportation, and remediation using Clarity smart contracts on the Stacks blockchain.

## System Overview

This system provides a complete solution for hazardous waste management with the following key features:

### Core Functionality

- **Waste Characterization**: Manages waste classification, properties, and disposal method verification
- **Transportation Manifests**: Tracks waste movement from generator to disposal facility
- **Facility Management**: Handles disposal facility acceptance and capacity management
- **Regulatory Compliance**: Ensures adherence to environmental regulations and reporting requirements
- **Emergency Response**: Coordinates spill containment and emergency response procedures
- **Long-term Monitoring**: Tracks liability and environmental impact over time

### Smart Contracts

The system consists of five interconnected Clarity smart contracts:

1. **waste-characterization.clar** - Core waste classification and properties management
2. **transportation-manifest.clar** - Transportation tracking and manifest management
3. **facility-management.clar** - Disposal facility operations and acceptance
4. **compliance-reporting.clar** - Regulatory compliance and cost allocation
5. **emergency-monitoring.clar** - Emergency response and long-term monitoring

## Architecture

### Data Flow

1. Waste generators characterize waste using the waste-characterization contract
2. Transportation manifests are created and tracked through the transportation-manifest contract
3. Disposal facilities accept waste through the facility-management contract
4. Compliance reporting is automated through the compliance-reporting contract
5. Emergency response and monitoring data is managed by the emergency-monitoring contract

### Key Features

- **Transparent Cost Allocation**: All costs are tracked and allocated transparently
- **Regulatory Compliance**: Built-in compliance checks and reporting
- **Emergency Coordination**: Real-time emergency response coordination
- **Liability Management**: Long-term liability tracking and management
- **Audit Trail**: Complete immutable audit trail for all operations

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for testing

### Installation

\`\`\`bash
# Clone the repository
git clone <repository-url>
cd hazardous-waste-system

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
# Run all tests
npm test

# Run specific test file
npm test waste-characterization.test.js

# Run tests in watch mode
npm run test:watch
\`\`\`

## Contract Interfaces

### Waste Characterization

- `characterize-waste`: Register new waste with properties and classification
- `verify-disposal-method`: Verify appropriate disposal method for waste type
- `get-waste-info`: Retrieve waste characterization data

### Transportation Manifest

- `create-manifest`: Create new transportation manifest
- `update-manifest-status`: Update manifest status during transport
- `complete-transport`: Mark transport as completed

### Facility Management

- `register-facility`: Register new disposal facility
- `accept-waste`: Accept waste at facility
- `update-capacity`: Update facility capacity

### Compliance Reporting

- `generate-report`: Generate compliance report
- `allocate-costs`: Allocate costs for waste disposal
- `verify-compliance`: Verify regulatory compliance

### Emergency Monitoring

- `report-emergency`: Report emergency incident
- `coordinate-response`: Coordinate emergency response
- `monitor-long-term`: Track long-term environmental impact

## Security Considerations

- All contracts use proper access controls
- Critical operations require multi-signature approval
- Emergency procedures can be triggered by authorized personnel
- All data is immutably stored on the blockchain

## Compliance

This system is designed to meet:

- EPA hazardous waste regulations (RCRA)
- DOT transportation requirements
- State and local environmental regulations
- International waste management standards

## Contributing

Please read CONTRIBUTING.md for details on our code of conduct and the process for submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
