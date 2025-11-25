# Mushroom Cultivation Substrate Batch Tracking

A blockchain-based specialty agriculture platform for managing mushroom cultivation operations. This smart contract system enables transparent tracking of substrate preparation, environmental monitoring, colonization progress, harvest coordination, and yield optimization.

## Overview

The Mushroom Cultivation Substrate Batch Tracking platform provides a decentralized solution for mushroom farms to maintain accurate records of their cultivation processes. From substrate preparation through harvest, every stage is tracked on-chain, ensuring traceability, quality control, and operational efficiency.

## Key Features

### Substrate Management
- Track substrate batch preparation with composition details
- Record sterilization and pasteurization processes
- Monitor substrate quality metrics
- Manage batch lifecycle from preparation to colonization

### Environmental Monitoring
- Log temperature, humidity, and CO2 levels
- Track environmental conditions across growing chambers
- Alert on parameter deviations
- Maintain historical environmental data

### Colonization Tracking
- Monitor mycelium growth progress
- Record inoculation dates and strain information
- Track colonization completion percentages
- Identify contamination events early

### Harvest Coordination
- Schedule and record harvest events
- Track yield data by batch and flush
- Calculate productivity metrics
- Optimize harvest timing based on historical data

### Yield Optimization
- Analyze performance across batches
- Compare substrate formulations
- Identify optimal growing conditions
- Generate insights for continuous improvement

## Smart Contract Architecture

The platform is built on the Stacks blockchain using Clarity smart contracts, ensuring:
- **Immutable Records**: All cultivation data is permanently recorded
- **Transparency**: Stakeholders can verify operations
- **Automation**: Smart contract logic enforces process compliance
- **Data Integrity**: Cryptographic validation prevents tampering

## Use Cases

### Commercial Mushroom Farms
- Standardize operations across multiple growing rooms
- Maintain regulatory compliance documentation
- Optimize resource allocation and yields
- Provide traceability for B2B customers

### Research Facilities
- Document experimental growing protocols
- Compare strain performance objectively
- Share reproducible cultivation data
- Collaborate across research teams

### Specialty Growers
- Track rare or medicinal mushroom varieties
- Document organic certification compliance
- Demonstrate quality standards to premium markets
- Build brand trust through transparency

## Technical Benefits

- **Decentralized Data Storage**: No single point of failure
- **Audit Trail**: Complete history of all operations
- **Access Control**: Role-based permissions for farm staff
- **Integration Ready**: APIs for sensor systems and farm management tools

## Getting Started

This project uses Clarinet for Clarity smart contract development.

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Stacks wallet for deployment

### Installation
```bash
# Clone the repository
git clone https://github.com/yomijoy658/Mushroom-cultivation-substrate-batch-tracking.git

# Navigate to project directory
cd Mushroom-cultivation-substrate-batch-tracking

# Install dependencies
npm install

# Check contract syntax
clarinet check
```

### Development
```bash
# Run contract tests
clarinet test

# Start local development environment
clarinet integrate
```

## Project Structure
```
├── contracts/          # Clarity smart contracts
├── tests/             # Contract test files
├── settings/          # Network configuration
└── Clarinet.toml      # Project configuration
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

MIT License

## Contact

For questions or support, please open an issue in the GitHub repository.
