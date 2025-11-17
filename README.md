# Dental Office Patient Record Retention Compliance

## Overview

A records management platform built with Clarity smart contracts that tracks retention periods, coordinates storage, and ensures regulatory compliance for dental office patient records. This system helps dental practices maintain legal obligations regarding patient record retention, automate compliance workflows, and provide audit trails for regulatory oversight.

## System Description

### Purpose

The Dental Record Retention Manager contract provides a decentralized solution for managing patient records with automated retention tracking. It ensures that records are retained for the appropriate periods based on regulatory requirements and facilitates proper record destruction while maintaining compliance with HIPAA and state-specific retention laws.

### Key Features

- **Record Tracking**: Maintain comprehensive records of patient files with creation dates and storage locations
- **Retention Period Management**: Enforce minimum retention periods based on regulatory requirements
- **Automatic Destruction Coordination**: Track when records become eligible for destruction
- **Compliance Verification**: Verify that records meet regulatory retention requirements before disposal
- **Audit Trail**: Maintain immutable logs of all record lifecycle events
- **Storage Coordination**: Track physical and digital storage locations for records
- **Legal Protection**: Provide documentation of proper record management practices

### Regulatory Context

This system addresses requirements from:
- **HIPAA Privacy Rule**: Requires retention of medical records for a minimum period
- **State Dental Regulations**: Varying retention periods by jurisdiction
- **IRS Regulations**: 7-year retention for financial records related to treatment
- **OSHA Requirements**: Maintenance of occupational health records

## Architecture

### Core Components

1. **Record Storage**: Maps patient records with metadata including creation date, record type, and status
2. **Retention Rules**: Defines minimum retention periods (e.g., 6 years active, 6 years archived)
3. **Destruction Tracking**: Records destruction events and dates
4. **Compliance Checks**: Validates records meet retention requirements
5. **Storage Locations**: Tracks physical and digital storage information

### Data Model

```
Record:
  - patient-id: bytes
  - creation-date: uint
  - record-type: string
  - status: 'active' | 'archived' | 'ready-for-destruction'
  - storage-location: string
  - destruction-date: optional uint
```

## Smart Contract Details

### Contract: dental-record-retention-manager

Located in `contracts/dental-record-retention-manager.clar`

#### Main Functions

- `register-record`: Create a new patient record entry with retention requirements
- `archive-record`: Move a record to archived status
- `mark-for-destruction`: Mark a record as ready for destruction if retention period satisfied
- `execute-destruction`: Record the actual destruction of a record
- `check-retention-compliance`: Verify if a record meets minimum retention period
- `get-record-info`: Retrieve details about a specific record
- `get-storage-info`: Get storage location information for a record

#### Key Operations

1. **Record Registration**: Medical staff registers new patient records with initial metadata
2. **Retention Monitoring**: System tracks elapsed time against retention requirements
3. **Compliance Verification**: Before destruction, system verifies minimum retention period has passed
4. **Destruction Coordination**: Document destruction events on the blockchain for audit purposes
5. **Report Generation**: Query capabilities for compliance reporting

## Technology Stack

- **Language**: Clarity (CVM2)
- **Blockchain**: Stacks Network
- **Framework**: Clarinet
- **Testing**: Vitest + Clarinet test suite

## Getting Started

### Prerequisites

- Node.js 16+
- Clarinet CLI
- Stacks Wallet (for testnet interaction)

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Dental-office-patient-record-retention-compliance

# Install dependencies
npm install

# Check contract syntax
clarinet check

# Run tests
npm test
```

### Development Workflow

1. Create a development branch for new features
2. Write or modify contracts in `contracts/`
3. Run `clarinet check` to validate syntax
4. Write tests in `tests/`
5. Run `npm test` to execute test suite
6. Submit pull request for review

### Testing

```bash
# Check all contracts
clarinet check

# Run test suite
npm test

# Run specific test
npm test -- test-name
```

## File Structure

```
Dental-office-patient-record-retention-compliance/
├── contracts/
│   └── dental-record-retention-manager.clar
├── tests/
│   └── dental-record-retention-manager.test.ts
├── settings/
│   └── Devnet.toml
├── Clarinet.toml
├── package.json
├── tsconfig.json
├── vitest.config.js
└── README.md
```

## Configuration

### Clarinet.toml

The `Clarinet.toml` file defines project structure, contract locations, and deployment settings.

### Environment Variables

Create a `.env` file for local development:

```
STACKS_NETWORK=testnet
STACKS_WALLET_ADDRESS=<your-address>
```

## Compliance and Security

### Security Considerations

- All record operations are immutable and auditable
- Retention period enforcement prevents premature destruction
- Storage locations tracked for data integrity verification
- Access control ensures only authorized personnel can execute destruction

### Audit Capabilities

- Complete transaction history on Stacks blockchain
- Immutable record of all retention compliance checks
- Timestamped destruction events
- Queryable compliance reports

## Contributing

1. Create a feature branch from `development`
2. Make changes and ensure `clarinet check` passes
3. Write or update tests
4. Submit a pull request with detailed description
5. Address review feedback
6. Merge to `development`, then release to `main`

## Deployment

### Testnet Deployment

```bash
clarinet deployments generate --network testnet
clarinet deployment apply --network testnet
```

### Mainnet Deployment

```bash
clarinet deployments generate --network mainnet
clarinet deployment apply --network mainnet
```

## API Documentation

See `PR-DETAILS.md` in the development branch for contract function documentation and usage examples.

## Support

For issues or questions:
1. Check existing GitHub issues
2. Create a new issue with detailed description
3. Include contract deployment address if applicable

## License

Proprietary - Dental Office Management System

## Changelog

### Version 1.0.0
- Initial contract deployment
- Core record retention tracking
- Compliance verification
- Destruction coordination

---

**Last Updated**: November 2025
**Maintainer**: Dental Practice Management Team
