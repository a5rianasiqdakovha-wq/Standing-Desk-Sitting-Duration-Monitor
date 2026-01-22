# Standing Desk Sitting Duration Monitor

## Overview

The Standing Desk Sitting Duration Monitor is a blockchain-based system that tracks and exposes the harsh reality of standing desk usage. This smart contract suite monitors desk height adjustment patterns to reveal the uncomfortable truth: most standing desks remain in their lowest position, transforming from ergonomic investment to expensive stationary furniture.

## The Problem

Standing desks promise improved health and productivity through alternating between sitting and standing positions. However, the reality often falls short:

- Users purchase expensive height-adjustable desks with good intentions
- Initial enthusiasm leads to frequent position changes
- Over time, adjustment frequency dramatically decreases
- Eventually, desks remain in sitting position indefinitely
- The standing desk becomes an overpriced regular desk

## Solution

This smart contract system provides transparent, immutable tracking of desk position adjustment patterns. By recording timestamps and durations in permanent sitting positions, it creates an honest record of actual desk usage versus intended usage.

## Core Features

### Permanent Sitting Position Lock Detection

Monitors and records when a desk hasn't been adjusted for extended periods (6+ months), indicating complete abandonment of standing functionality.

**Key Capabilities:**
- Timestamp recording of last height adjustment
- Duration calculation for continuous sitting periods
- Alert system for extended inactivity
- Historical pattern analysis
- Immutable record of usage degradation

### Expensive Coat Rack Conversion Tracking

Identifies the exact moment when standing becomes "that thing I did once" - when the desk permanently transitions from active height-adjustable workstation to static furniture.

**Key Capabilities:**
- Conversion event timestamping
- Standing frequency decline metrics
- Cost-per-use calculations
- Comparative analysis of initial vs. current usage
- Reality-check reports for owners

## Technical Architecture

### Smart Contracts

1. **permanent-sitting-position-lock.clar**
   - Tracks continuous sitting duration
   - Records adjustment timestamps
   - Calculates inactivity periods
   - Triggers lock status indicators

2. **expensive-coat-rack-conversion-date.clar**
   - Monitors standing frequency decline
   - Identifies conversion threshold crossing
   - Records transition timestamps
   - Generates usage statistics

### Data Structures

Both contracts utilize efficient Clarity data maps to store:
- User identifiers (desk owners)
- Timestamp records
- Duration calculations
- Status flags
- Historical metrics

## Use Cases

1. **Personal Accountability** - Track your own desk usage honestly
2. **Corporate Wellness Programs** - Monitor actual vs. reported standing time
3. **Ergonomic Research** - Gather real-world usage data
4. **Purchase Decision Support** - Review actual usage patterns before buying
5. **Insurance/Health Programs** - Verify ergonomic equipment usage

## Smart Contract Features

- **No Cross-Contract Dependencies** - Each contract operates independently
- **Pure Clarity Implementation** - No trait usage, clean syntax
- **Efficient Data Storage** - Optimized map structures
- **Read-Only Functions** - Easy data querying
- **Public Functions** - Transparent interaction
- **Error Handling** - Comprehensive validation

## Getting Started

### Prerequisites

- Clarinet CLI installed
- Stacks wallet configured
- Basic understanding of Clarity smart contracts

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd Standing-Desk-Sitting-Duration-Monitor

# Check contract syntax
clarinet check

# Run tests
clarinet test

# Deploy to testnet
clarinet deploy --testnet
```

### Usage

```clarity
;; Record a desk adjustment
(contract-call? .permanent-sitting-position-lock record-adjustment tx-sender)

;; Check sitting duration
(contract-call? .permanent-sitting-position-lock get-sitting-duration tx-sender)

;; Check conversion status
(contract-call? .expensive-coat-rack-conversion-date check-conversion-status tx-sender)
```

## Project Structure

```
Standing-Desk-Sitting-Duration-Monitor/
├── contracts/
│   ├── permanent-sitting-position-lock.clar
│   └── expensive-coat-rack-conversion-date.clar
├── tests/
│   ├── permanent-sitting-position-lock.test.ts
│   └── expensive-coat-rack-conversion-date.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Development

### Testing

```bash
# Run all tests
clarinet test

# Run specific test
clarinet test tests/permanent-sitting-position-lock.test.ts
```

### Local Development

```bash
# Start local console
clarinet console

# Check contract syntax
clarinet check

# Generate deployment plan
clarinet deployment generate --testnet
```

## Contributing

Contributions are welcome! Please ensure:

1. All contracts pass `clarinet check`
2. Tests are included for new features
3. Code follows Clarity best practices
4. Documentation is updated

## License

MIT License - See LICENSE file for details

## Acknowledgments

Built with Clarinet and Clarity for the Stacks blockchain.

---

**Disclaimer:** This project is designed to provide honest tracking of standing desk usage patterns. Results may reveal uncomfortable truths about actual vs. intended ergonomic practices.
