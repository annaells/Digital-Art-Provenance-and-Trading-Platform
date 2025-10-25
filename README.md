# ArtVault

**A blockchain-based digital art provenance and marketplace platform built on Stacks**

## Overview

ArtVault provides artists with a decentralized solution for establishing artwork authenticity and trading digital art pieces. The platform connects creators, collectors, and professional appraisers in a transparent ecosystem where provenance is permanently recorded on-chain.

## Key Features

### For Artists
- **Portfolio Management**: Register and maintain a verified digital portfolio
- **Artwork Minting**: Create permanent records of your art pieces with complete metadata
- **Revenue Tracking**: Monitor sales and earnings across your entire collection
- **Reputation System**: Build credibility through successful transactions

### For Collectors
- **Verified Provenance**: Every artwork comes with complete ownership history
- **Secure Transactions**: All purchases are recorded immutably on the blockchain
- **Authentication**: Buy with confidence knowing each piece is verified

### For Appraisers
- **Professional Certification**: Register as a certified art appraiser
- **Specialization Areas**: Define your expertise in specific art mediums
- **Performance Tracking**: Build your rating through quality appraisals

## Technical Specifications

### Smart Contract Functions

#### Artist Registration
```clarity
(onboard-artist)
```
Register as a verified artist on the platform. No parameters required.

#### Artwork Creation
```clarity
(mint-artwork medium asking-price dimensions year-created description provenance)
```
Create a new artwork record with complete metadata including:
- Medium (oil, digital, sculpture, etc.)
- Asking price (minimum 500 units)
- Physical dimensions
- Year of creation
- Detailed description
- Provenance information

#### Data Retrieval
```clarity
(fetch-artist principal)
(fetch-artwork artwork-id)
(treasury-balance)
```

## Economic Model

- **Commission Rate**: 2.5% on all sales
- **Treasury System**: Fees accumulate in protocol treasury
- **Maximum Portfolio**: 500 artworks per artist

## Getting Started

### Prerequisites
- Stacks wallet with STX tokens
- Basic understanding of blockchain transactions

### Installation

1. Clone the repository
```bash
git clone https://github.com/yourusername/artvault
cd artvault
```

2. Deploy the contract using Clarinet
```bash
clarinet deploy
```

3. Interact via Clarinet console
```bash
clarinet console
```

## Usage Examples

### Register as an Artist
```clarity
(contract-call? .artvault onboard-artist)
```

### Mint Your First Artwork
```clarity
(contract-call? .artvault mint-artwork 
    "Oil on Canvas" 
    u50000 
    "24x36 inches" 
    u2024 
    "Abstract landscape with vibrant colors" 
    "Created in artist's NYC studio")
```

## Security Features

- Admin-controlled system pause mechanism
- Artist authentication requirements
- Portfolio size limitations
- Price validation checks
- Comprehensive error handling

## Data Structures

### Artist Profile
- Authentication status
- Portfolio size
- Reputation score
- Activity timestamps
- Revenue tracking

### Artwork Record
- Creator principal
- Medium and dimensions
- Pricing information
- Marketplace availability
- Creation timestamp
- Provenance chain

## Development Roadmap

- [ ] Multi-signature gallery partnerships
- [ ] Fractional ownership support
- [ ] Auction mechanism integration
- [ ] Cross-chain bridge for expanded reach
- [ ] Mobile app interface

## Contributing

We welcome contributions! Please submit pull requests or open issues for bugs and feature requests.
