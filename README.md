# Community Garden Harvest Distribution Contract

A nature-inspired token distribution smart contract for the Stacks blockchain. This contract enables sustainable communities, environmental projects, and green DAOs to share digital harvest rewards based on community participation and garden plot contributions.

## Overview

The Community Garden Harvest Distribution Contract brings the spirit of community agriculture to blockchain technology. Head gardeners can manage community plots, coordinate growing seasons, and ensure fair distribution of harvest tokens to dedicated volunteer gardeners.

## Features

### Head Gardener Administration
- **Garden Management**: Oversee community plots and volunteer coordination
- **Seasonal Planning**: Launch growing seasons with defined harvest parameters
- **Volunteer Coordination**: Recruit and manage community gardeners
- **Plot Assignment**: Allocate individual garden plots with harvest rights

### Community Gardener Benefits
- **Harvest Collection**: Claim produce tokens based on plot assignments
- **Seasonal Participation**: Engage in time-bound growing cycles
- **Community Recognition**: Volunteer status and contribution tracking

### Sustainable Operations
- **Seed Certification**: Quality control for approved harvest tokens
- **Growing Seasons**: Natural time cycles for distribution periods
- **Community Focus**: Collaborative approach to resource sharing
- **Environmental Integrity**: Sustainable and organic distribution model

## Contract Functions

### Head Gardener Functions
```clarity
;; Register seed catalog (token contract)
(register-seed-catalog (seeds <harvest-token-trait>))

;; Plan new growing season
(plan-growing-season (total-yield uint) (yield-per-visit uint) (season-length uint))

;; Assign garden plot to community member
(assign-garden-plot (gardener principal) (plot-yield uint))

;; Recruit volunteer gardener
(recruit-volunteer (gardener principal))

;; End growing season
(end-growing-season)
```

### Community Gardener Functions
```clarity
;; Harvest produce from assigned plot
(harvest-produce (seeds <harvest-token-trait>))
```

### Read-Only Functions
```clarity
;; Check harvest collected by gardener
(get-harvest-collected (gardener principal))

;; Verify plot assignment status
(has-assigned-plot (gardener principal))

;; Check volunteer gardener status
(is-volunteer-gardener (gardener principal))

;; Get comprehensive garden status
(get-garden-status)
```

## Quick Start

### 1. Deploy the Garden Contract
```bash
clarinet deploy --testnet gardening-harvest-contract
```

### 2. Register Your Seed Catalog
```clarity
(contract-call? .gardening-harvest-contract register-seed-catalog .harvest-token-contract)
```

### 3. Plan Growing Season
```clarity
(contract-call? .gardening-harvest-contract plan-growing-season 
  u2000000    ;; total seasonal yield
  u8000       ;; yield per harvest visit
  u1500       ;; growing season duration in blocks
)
```

### 4. Assign Garden Plots
```clarity
(contract-call? .gardening-harvest-contract recruit-volunteer 'SP1GARDENER...)
(contract-call? .gardening-harvest-contract assign-garden-plot 'SP1GARDENER... u40000)
```

### 5. Begin Harvesting
Community gardeners can now call `harvest-produce` to collect their share of the seasonal yield.

## Security & Sustainability

- **Head Gardener Authority**: Only the head gardener can manage plots and seasons
- **Certified Seeds**: Quality control prevents contaminated token distribution
- **Seasonal Boundaries**: Natural growing cycles limit distribution periods
- **Plot Tracking**: Fair allocation prevents over-harvesting
- **Community Integrity**: Volunteer validation ensures legitimate participation

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 400 | ERR-NOT-HEAD-GARDENER | Only head gardener can perform this action |
| 401 | ERR-ALREADY-HARVESTED | Maximum plot yield has been collected |
| 402 | ERR-PLOT-NOT-ASSIGNED | Gardener has no allocated garden plot |
| 403 | ERR-INSUFFICIENT-YIELD | Not enough yield remaining for harvest |
| 404 | ERR-STOREHOUSE-EMPTY | Community storehouse has been depleted |
| 405 | ERR-GROWING-SEASON-ENDED | Harvest period has concluded |
| 406 | ERR-NO-SEED-CATALOG | Seed catalog has not been established |
| 407 | ERR-CONTAMINATED-SEEDS | Invalid or unapproved seed contract |
| 408 | ERR-INVALID-HARVEST-SIZE | Harvest amount outside valid range |
| 409 | ERR-SEASON-OVERRUN | Growing season duration too long |
| 410 | ERR-GARDEN-RESTRICTED | Invalid or restricted gardener address |

## Use Cases

### Environmental Communities
- **Sustainability DAOs**: Community-managed environmental token distribution
- **Green Projects**: Reward systems for ecological participation and conservation
- **Urban Farming**: Digital representation of community garden participation

### Agricultural Initiatives
- **Cooperative Farming**: Shared harvest distribution among community members
- **Educational Gardens**: Learning incentives for agricultural and environmental education
- **Community Supported Agriculture**: Token rewards for CSA participation

### Environmental NFT Projects
- **Carbon Credit Distribution**: Merit-based environmental impact rewards
- **Conservation Tokens**: Recognition for biodiversity and habitat protection efforts
- **Regenerative Agriculture**: Rewards for sustainable farming practices

## Testing

```bash
# Run environmental impact tests
clarinet test

# Validate sustainable operations
clarinet check

# Analyze community distribution fairness
clarinet analyze
```

## Integration Examples

### Community Dashboard
```javascript
// Check garden plot status
const plotStatus = await contractCall({
  contractAddress: 'ST1...GARDEN',
  contractName: 'gardening-harvest-contract', 
  functionName: 'has-assigned-plot',
  functionArgs: [standardPrincipalCV(gardenerAddress)]
});
```

### Harvest Tracker
```javascript
// Monitor seasonal yield collection
const harvestCollected = await contractCall({
  contractAddress: 'ST1...GARDEN',
  contractName: 'gardening-harvest-contract',
  functionName: 'get-harvest-collected', 
  functionArgs: [standardPrincipalCV(gardenerAddress)]
});
```

## Seasonal Operations

### Growing Season Lifecycle
1. **Season Planning**: Head gardener sets yield parameters and duration
2. **Volunteer Recruitment**: Community members join as volunteer gardeners
3. **Plot Assignment**: Individual plots allocated with harvest rights
4. **Growing Period**: Active season with ongoing harvest collection
5. **Season Conclusion**: Natural end or early termination by head gardener

### Community Engagement Metrics
- **Volunteer Participation**: Active gardeners in current season
- **Plot Utilization**: Assigned vs. available garden plots
- **Harvest Distribution**: Yield collection patterns and fairness
- **Seasonal Success**: Completion rates and community satisfaction

## Environmental Impact

The contract promotes sustainable practices through:
- **Community Cooperation**: Shared resource management and collective harvesting
- **Seasonal Awareness**: Natural time cycles reflect real-world growing patterns
- **Quality Control**: Certified seeds ensure environmental integrity
- **Fair Distribution**: Equitable access to community harvest benefits

## Analytics Dashboard

Track community garden health with built-in metrics:
- **Active Plots**: Currently assigned and productive garden spaces
- **Harvest Yield**: Total and per-gardener production tracking
- **Volunteer Engagement**: Community participation and retention rates
- **Seasonal Performance**: Growing cycle success and optimization insights
