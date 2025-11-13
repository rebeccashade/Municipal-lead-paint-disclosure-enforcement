# Municipal Lead Paint Disclosure Enforcement

## Overview

A blockchain-based housing safety platform that enforces lead-based paint disclosure requirements, verifies EPA pamphlet distribution, tracks compliance, and ensures tenant protection in pre-1978 residential properties.

## Purpose

This platform addresses critical lead hazard disclosure requirements:

- **Disclosure Compliance**: Ensure proper lead-based paint disclosure statements
- **Pamphlet Distribution**: Verify EPA "Protect Your Family from Lead" pamphlet delivery
- **Regulatory Enforcement**: Track violations and enforce compliance
- **Tenant Protection**: Safeguard tenant rights to lead hazard information
- **Transaction Documentation**: Maintain immutable records of disclosure activities

## Key Features

### Disclosure Management
- Record disclosure statement completion for property transactions
- Track acknowledgment by all parties (seller, buyer, agent)
- Document lead-based paint presence or absence
- Store records and reports availability information

### EPA Pamphlet Tracking
- Verify pamphlet distribution to prospective buyers/tenants
- Document receipt acknowledgment
- Maintain distribution timestamps
- Track compliance across properties

### Violation Enforcement
- Issue citations for non-compliance
- Track violation severity and type
- Document corrective actions
- Monitor resolution timelines

### Inspection Coordination
- Schedule and document lead inspections
- Record risk assessments
- Track 10-day inspection period compliance
- Maintain inspection results

## Smart Contract: lead-disclosure-enforcer

The core contract manages:
- Disclosure form submission and tracking
- EPA pamphlet distribution verification
- Violation issuance and resolution
- Property compliance status
- Historical disclosure records

## Use Cases

### Municipal Housing Authorities
- Enforce federal lead disclosure requirements
- Issue violations for non-compliance
- Track city-wide compliance rates

### Property Owners/Sellers
- Submit disclosure statements
- Document pamphlet distribution
- Maintain compliance records

### Real Estate Agents
- Verify disclosure completion before transactions
- Ensure all parties receive required information
- Document transaction compliance

### Tenants/Buyers
- Verify disclosure statement authenticity
- Confirm pamphlet receipt
- Access property lead history

## Technical Architecture

Built on Stacks blockchain using Clarity smart contracts:
- Transparent compliance tracking
- Immutable disclosure records
- Decentralized enforcement
- Federal regulation adherence

## Benefits

- **Legal Protection**: Clear documentation of disclosure compliance
- **Public Safety**: Ensures families receive lead hazard information
- **Enforcement**: Streamlined violation tracking and resolution
- **Transparency**: Public access to property disclosure history
- **Accountability**: Immutable record of all compliance activities

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet configured
- Understanding of lead disclosure regulations

### Installation

```bash
# Clone the repository
git clone https://github.com/rebeccashade/Municipal-lead-paint-disclosure-enforcement.git

# Navigate to project directory
cd Municipal-lead-paint-disclosure-enforcement

# Check contract syntax
clarinet check

# Run tests
clarinet test
```

### Contract Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet
clarinet deploy --mainnet
```

## Contract Interface

### Key Functions
- `submit-disclosure-form`: Record disclosure statement completion
- `verify-pamphlet-distribution`: Confirm EPA pamphlet delivery
- `issue-violation`: Cite non-compliance
- `resolve-violation`: Document corrective actions
- `get-property-compliance`: Check property disclosure status

## Regulatory Compliance

Designed to meet:
- EPA 40 CFR Part 745 (Lead-Based Paint Disclosure Rule)
- Residential Lead-Based Paint Hazard Reduction Act (Title X)
- HUD Lead Safe Housing Rule
- State and local lead disclosure ordinances

## Security Considerations

- Access control for municipal enforcement officers
- Data integrity for disclosure records
- Protection against unauthorized modifications
- Privacy considerations for property information
- Audit trail immutability

## Penalties for Non-Compliance

Federal law provides for:
- Civil penalties up to $16,000 per violation
- Criminal penalties for knowing violations
- Liability for damages and costs

This platform helps property owners avoid penalties through proper documentation.

## Contributing

Contributions are welcome! Please ensure:
- Code follows Clarity best practices
- Comprehensive testing included
- Documentation updated
- Regulatory requirements addressed

## License

MIT License - see LICENSE file for details

## Support

For questions or issues:
- Open a GitHub issue
- Contact: rebeccashade564@gmail.com

## Acknowledgments

Built with Clarinet and Stacks blockchain technology to advance housing safety and lead hazard disclosure compliance.
