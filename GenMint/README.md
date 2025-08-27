# GenMint 🎨

**Generative Art Platform on Stacks Blockchain**

GenMint is a decentralized platform that enables artists and developers to create, share, and mint algorithmically generated NFTs on the Stacks blockchain. By leveraging Bitcoin's security through Stacks, GenMint provides a unique ecosystem for generative art that combines creative expression with blockchain technology.

## ✨ Features

### For Artists & Developers
- **Algorithm Registry**: Register your generative art algorithms and earn from each use
- **Customizable Parameters**: Control pricing, descriptions, and algorithm visibility  
- **Royalty System**: Earn ongoing royalties from secondary sales (up to 10%)
- **Creator Analytics**: Track usage statistics and earnings from your algorithms

### For Collectors & Art Enthusiasts  
- **Unique Generative NFTs**: Each piece is algorithmically generated with a unique seed
- **Transparent Provenance**: All generation parameters stored on-chain
- **Bitcoin-Secured**: Leverages Bitcoin's security through Stacks blockchain
- **Low Fees**: Efficient minting with reasonable gas costs

### Platform Features
- **SIP-009 Compliant**: Full NFT standard compatibility
- **Decentralized**: No central authority controls the art generation
- **Open Source**: Transparent smart contract code
- **Extensible**: Easy to add new algorithms and features

## 🚀 Quick Start

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) for local development
- [Stacks Wallet](https://www.hiro.so/wallet) for interacting with the contract
- STX tokens for minting and transactions

### Installation

```bash
# Clone the repository
git clone https://github.com/IgbuduCH/genmint.git
cd genmint

# Install dependencies
clarinet requirements

# Run tests
clarinet test

# Deploy locally
clarinet console
```

## 📋 Smart Contract Overview

### Core Functions

#### For Algorithm Creators
```clarity
;; Register a new generative algorithm
(register-algorithm algorithm-id name description price)

;; Toggle algorithm availability
(toggle-algorithm-status algorithm-id)
```

#### For NFT Minters
```clarity
;; Mint a generative NFT using an algorithm
(mint-generative-nft algorithm-id seed uri royalty-percentage)

;; Transfer NFT to another user
(transfer token-id sender recipient)
```

#### Read-Only Functions
```clarity
;; Get algorithm details
(get-algorithm algorithm-id)

;; Get token metadata including generation parameters
(get-token-metadata token-id)

;; Get platform statistics
(get-platform-stats)
```

### Key Data Structures

- **Algorithms**: Registered generative art algorithms with creator info and pricing
- **Token Metadata**: Links each NFT to its generation algorithm and parameters
- **Usage Statistics**: Tracks popularity and usage of different algorithms
- **Royalty System**: Manages ongoing creator compensation

## 💡 How It Works

1. **Algorithm Registration**: Artists register their generative algorithms with the platform
2. **Algorithm Discovery**: Users browse available algorithms and their examples
3. **NFT Generation**: Users select an algorithm and provide a unique seed value
4. **Minting Process**: The contract mints an NFT with the generation parameters stored on-chain
5. **Ownership & Trading**: NFTs can be transferred, traded, and sold with royalties to creators

## 🏗️ Architecture

### Smart Contract Design
- **Modular**: Separate concerns for algorithms, NFTs, and platform management
- **Upgradeable**: Admin functions allow for platform improvements
- **Gas Efficient**: Optimized for cost-effective minting and transfers
- **Secure**: Multiple validation layers and access controls

### Algorithm Integration
- Algorithms are referenced by ID, allowing for flexible off-chain implementation
- Seeds provide deterministic generation while ensuring uniqueness
- Metadata links enable rich display of generated art

## 📊 Economics

### Fee Structure
- **Platform Fee**: 5% of algorithm usage price (adjustable by admin)
- **Creator Royalties**: Up to 10% on secondary sales
- **Algorithm Pricing**: Set by individual algorithm creators

### Revenue Streams
- Algorithm creators earn from each use of their algorithms
- Platform earns fees from all transactions
- Collectors benefit from owning unique, algorithmically generated art

## 🛣️ Roadmap

- [ ] **Phase 1**: Core smart contract and basic frontend
- [ ] **Phase 2**: Algorithm marketplace and discovery features  
- [ ] **Phase 3**: Advanced generation parameters and previews
- [ ] **Phase 4**: Mobile app and social features
- [ ] **Phase 5**: Cross-chain compatibility and integrations

## 🤝 Contributing

We welcome contributions! 

### Development Setup
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 🙏 Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Hiro for development tools and documentation
- The generative art community for inspiration and feedback
