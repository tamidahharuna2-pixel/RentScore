
RentScore is a decentralized credit scoring system that enables renters to build verified payment histories on the blockchain. By recording rent payments and property management interactions on-chain, renters can establish a transparent, portable credit profile that follows them across rentals and jurisdictions.

## Core Features

### For Renters
- **Verified Payment History**: Record on-chain proof of timely rent payments
- **Portable Credit Profile**: Build a reputation that moves with you
- **Score Calculation**: Automated credit scoring based on payment consistency
- **Payment Records**: Immutable record of all rental transactions
- **Profile Management**: Control and view your rental history

### For Landlords & Property Managers
- **Tenant Verification**: Access verified renter payment histories
- **Payment Recording**: Log rent payments directly to the blockchain
- **Report Management**: File and track late payments or issues
- **Tenant Assessment**: View comprehensive renter profiles before leasing

### For the System
- **Decentralized Trust**: No central authority controls renter data
- **Transparency**: All records are auditable and verifiable
- **Privacy Preserving**: Only relevant payment data is stored
- **Tamper Proof**: Blockchain-based records cannot be altered

## How It Works

1. **Registration**: Renters and landlords register on the platform
2. **Property Setup**: Landlords register properties with rent amounts
3. **Payment Recording**: Rent payments are logged with timestamps
4. **Score Calculation**: System calculates scores based on payment history
5. **Profile Access**: Authorized parties can view renter profiles and scores

## Smart Contract Architecture

The RentScore contract manages:
- Renter profile registration and data
- Landlord/property manager accounts
- Property listings and rent specifications
- Payment recording and verification
- Credit score calculation algorithms
- Late payment and dispute reporting
- Access control and permissions

## Technical Specifications

- **Language**: Clarity
- **Platform**: Stacks Blockchain
- **Development Tool**: Clarinet CLI
- **Testing Framework**: Clarinet test suite

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm
- Basic understanding of Clarity smart contracts

### Installation

```bash
cd RentScore
clarinet check
```

### Running Tests

```bash
clarinet test
```

### Contract Deployment

```bash
clarinet deploy
```

## Use Cases

1. **First-Time Renters**: Build credit history from scratch
2. **Mobile Renters**: Carry verified history when moving cities/states
3. **Credit Building**: Establish financial responsibility through rent
4. **Landlord Protection**: Screen tenants with verified data
5. **Dispute Resolution**: Reference immutable payment records

## Benefits

- **For Renters**: Build credit, prove reliability, access better rentals
- **For Landlords**: Reduce risk, verify tenant history, streamline screening
- **For Society**: Create more transparent, fair rental markets

## Project Structure

```
RentScore/
├── contracts/
│   └── rent-score.clar
├── tests/
│   └── rent-score.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── pr-description.md
│   ├── pr-title.txt
│   └── commit-message.txt
├── Clarinet.toml
├── package.json
└── README.md
```

## License

MIT License - Feel free to use and modify as needed.

## Contributing

Contributions welcome! Please ensure all contracts pass `clarinet check` before submitting.

## Support

For issues or questions, please open an issue in the repository.
