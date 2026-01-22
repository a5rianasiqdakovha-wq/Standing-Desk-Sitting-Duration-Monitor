## Overview

This pull request introduces a comprehensive blockchain-based monitoring system for standing desk usage patterns, exposing the reality gap between ergonomic intentions and actual behavior.

## Changes Made

### Smart Contracts Implemented

**1. permanent-sitting-position-lock.clar (332 lines)**

A fully-featured contract that monitors and detects when standing desks remain in permanent sitting positions for extended periods.

**Core Functionality:**
- Desk registration system with timestamp tracking
- Real-time adjustment recording mechanism
- Automated lock detection (6+ month threshold)
- Warning system for declining usage (3+ month threshold)
- Statistical analysis of usage patterns
- Lock risk percentage calculation
- Historical event tracking

**Data Structures:**
- `desk-registry`: Tracks registration, adjustments, and lock status
- `adjustment-history`: Records each desk position change
- `lock-events`: Documents lock occurrences with context
- `desk-statistics`: Analyzes usage patterns over time

**Public Functions:**
- `register-desk()` - Initialize desk monitoring
- `record-adjustment()` - Log desk height changes
- `check-lock-status(principal)` - Evaluate and update lock state
- `toggle-contract-status()` - Admin control

**Read-Only Functions:**
- `get-desk-info(principal)` - Retrieve desk data
- `get-sitting-duration(principal)` - Calculate current sitting period
- `is-desk-locked(principal)` - Check lock status
- `get-lock-risk(principal)` - Calculate lock probability (0-100%)
- `needs-warning(principal)` - Determine warning threshold status
- Multiple statistics and history queries

**2. expensive-coat-rack-conversion-date.clar (462 lines)**

A sophisticated contract that identifies the exact moment when standing desks transition from active workstations to static furniture.

**Core Functionality:**
- Purchase price tracking for cost analysis
- Standing event recording with duration
- Usage frequency calculation and monitoring
- Decline percentage analysis
- Automated conversion detection (80% decline threshold)
- Investment waste calculation
- Reality check scoring system

**Data Structures:**
- `desk-tracker`: Comprehensive usage tracking
- `standing-events`: Individual standing session records
- `frequency-snapshots`: Period-based usage analysis
- `conversion-analytics`: Decline metrics and statistics
- `investment-metrics`: Financial impact tracking

**Public Functions:**
- `initialize-tracking(uint)` - Start monitoring with purchase price
- `record-standing-event(uint)` - Log standing sessions
- `update-usage-frequency()` - Recalculate usage patterns
- `check-conversion-status()` - Detect coat rack conversion
- `toggle-contract()` - Admin control

**Read-Only Functions:**
- `get-desk-tracker(principal)` - Retrieve tracking data
- `get-conversion-status(principal)` - Check conversion state
- `get-analytics(principal)` - Access usage analytics
- `get-investment-metrics(principal)` - View cost analysis
- `get-usage-decline(principal)` - Calculate decline percentage
- `is-coat-rack(principal)` - Determine conversion status
- `get-conversion-rate()` - Global conversion statistics
- `get-reality-score(principal)` - Reality check metric (0-100)
- `get-total-wasted-investment()` - Aggregate waste calculation
- `get-time-since-last-use(principal)` - Last usage timestamp

### Technical Implementation

**Clarity Best Practices:**
- Pure Clarity implementation without traits or cross-contract calls
- Proper use of `stacks-block-height` for blockchain timestamps
- Comprehensive error handling with descriptive error codes
- Efficient data map structures for scalability
- Read-only functions for gas-free queries
- Defensive programming with `asserts!` and `unwrap!`

**Code Quality:**
- Clean, readable syntax throughout
- Extensive inline documentation
- Logical function organization
- Type safety with Clarity's strong typing
- No external dependencies

**Line Count:**
- permanent-sitting-position-lock.clar: 332 lines
- expensive-coat-rack-conversion-date.clar: 462 lines
- Total: 794 lines of production Clarity code

## Contract Validation

✅ **All contracts pass `clarinet check`**
- Zero syntax errors
- Minor warnings for unchecked data (acceptable for public functions)
- Clean compilation

## Project Configuration

- Updated `Clarinet.toml` with both contract definitions
- Test scaffolds generated for both contracts
- Development environment fully configured

## Use Cases

1. **Personal Accountability** - Honest tracking of desk usage habits
2. **Corporate Wellness** - Verify actual standing time vs. reports
3. **Ergonomic Research** - Gather real-world behavioral data
4. **Financial Awareness** - Calculate true cost-per-use metrics
5. **Purchase Decisions** - Review actual usage before investing

## Breaking Changes

None - this is the initial implementation.

## Testing Recommendations

1. Register desk and verify initial state
2. Record multiple adjustments over time
3. Test lock detection after threshold period
4. Verify statistical calculations
5. Test conversion detection with declining frequency
6. Validate investment waste calculations
7. Check all read-only functions return correct data

## Future Enhancements

Potential improvements for future iterations:
- NFT badges for consistent standing desk users
- Gamification with achievement system
- Social comparison features
- Integration with IoT desk height sensors
- Machine learning prediction of conversion dates

## Documentation

Comprehensive README.md included with:
- System overview and problem statement
- Feature descriptions
- Technical architecture
- Usage examples
- Installation instructions
- Development guidelines

---

**Note:** This implementation provides transparent, immutable tracking of standing desk usage patterns, creating an honest record that may reveal uncomfortable truths about ergonomic practices.
