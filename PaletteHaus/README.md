# PaletteHaus 🎨

**A decentralized artistic project funding platform with exhibition-based milestone releases**

PaletteHaus is a revolutionary blockchain-based system that connects artists with patrons, enabling transparent and milestone-driven funding for artistic projects. Built on the Stacks blockchain using Clarity smart contracts, it creates a trustless environment where artistic vision meets community support.

## Overview

PaletteHaus transforms how artistic projects are funded and delivered by introducing a structured, milestone-based approach. Artists propose projects with detailed concepts and budgets, while patrons provide funding based on their confidence in the artistic vision. Funds are released incrementally as artists complete and document each showcase milestone.

### Core Principles

- **Transparency**: All project details, funding, and progress are publicly visible on-chain
- **Milestone-based releases**: Funds are released only when showcases are completed and approved
- **Community governance**: Patrons vote with their pledges to determine project approval
- **Artist accountability**: Artists must document their work at each stage
- **Fair funding**: Minimum pledge requirements ensure serious patron participation

## Key Features

### For Artists
- **Project Proposals**: Submit detailed artistic concepts with budget breakdowns
- **Showcase Management**: Design individual exhibition milestones with specific visions
- **Documentation System**: Upload artwork documentation for each completed showcase
- **Progressive Funding**: Receive payments as you complete each milestone
- **Creative Freedom**: Maintain artistic control while being accountable to supporters

### For Patrons
- **Selective Support**: Choose to support or critique projects based on artistic merit
- **Transparent Voting**: Your pledge amount determines your influence on project approval
- **Risk Mitigation**: Funds are held in escrow and released only upon milestone completion
- **Community Impact**: Participate in curating the artistic landscape
- **Investment Tracking**: Monitor your patronage across multiple projects

### For Curators
- **Quality Control**: Chief curator approves showcase completions
- **Platform Governance**: Maintain artistic standards and platform integrity
- **Project Oversight**: Monitor project progress and milestone achievements

## How It Works

### 1. Project Proposal Phase
Artists submit proposals including:
- **Concept Title**: A compelling name for their artistic vision (8+ characters)
- **Artistic Statement**: Detailed description of the project goals and vision (20+ characters)
- **Total Budget**: Project funding requirement (max 600,000,000 STX)
- **Showcase Count**: Number of exhibition milestones (1-5 showcases)

### 2. Exhibition Period
Once proposed, projects enter a 7-day exhibition window where:
- Patrons can pledge STX tokens (minimum 200 STX)
- Supporters indicate whether they support or critique the project
- Project approval requires 55% patron support weighted by pledge amounts
- All pledges are held in the contract escrow

### 3. Showcase Development
For approved projects, artists:
- Design individual showcases with specific visions and budget allocations
- Work on creating the artwork for each milestone
- Submit documentation when showcases are completed

### 4. Milestone Completion
When showcases are finished:
- Artists submit artwork documentation
- Chief curator reviews and approves the completion
- Allocated funds for that showcase are released to the artist
- Project progresses to the next milestone

### 5. Project Completion
Projects are marked as "COMPLETED" when all showcases are finished and approved.

## Smart Contract Architecture

### Core Data Structures

#### ArtisticProjects
Stores comprehensive project information:
```clarity
{
    artist: principal,              // Project creator
    concept-title: string,          // Project name
    artistic-statement: string,     // Detailed description
    total-budget: uint,            // Total funding needed
    showcase-count: uint,          // Number of milestones
    current-showcase: uint,        // Progress tracker
    proposal-block: uint,          // When proposed
    exhibition-close: uint,        // Exhibition deadline
    status: string,               // Current state
    total-patronage: uint,        // Support votes
    total-criticism: uint,        // Opposition votes
    total-patron-influence: uint  // Total voting power
}
```

#### ArtShowcases
Tracks individual project milestones:
```clarity
{
    budget-allocation: uint,        // Funds for this showcase
    showcase-vision: string,        // Specific milestone goals
    status: string,                // Current milestone status
    artwork-documentation: optional // Submitted work proof
}
```

#### PatronSupport
Records individual patron contributions:
```clarity
{
    pledge-amount: uint,           // STX pledged
    supports-project: bool,        // Support vs criticism
    invested-amount: uint         // Amount held in escrow
}
```

### Key Constants
- `MINIMUM_PATRON_PLEDGE`: 200 STX minimum participation
- `EXHIBITION_WINDOW`: 672 blocks (~7 days) for patron participation
- `PATRON_APPROVAL`: 550/1000 (55%) required support threshold
- `MAX_PROJECT_BUDGET`: 600,000,000 STX maximum project size

## Installation & Setup

### Prerequisites
- Stacks blockchain node or access to testnet/mainnet
- Clarinet development environment
- STX tokens for testing and deployment

### Local Development
1. Clone the repository:
```bash
git clone https://github.com/your-org/palettehaus
cd palettehaus
```

2. Install Clarinet:
```bash
npm install -g @hirosystems/clarinet-cli
```

3. Initialize project:
```bash
clarinet new palettehaus
cd palettehaus
```

4. Deploy the contract:
```bash
clarinet contract new PaletteHaus
# Copy the contract code to contracts/PaletteHaus.clar
```

5. Run tests:
```bash
clarinet test
```

### Mainnet Deployment
1. Configure your deployment settings in `Clarinet.toml`
2. Deploy using Clarinet or your preferred deployment tool
3. Verify contract deployment and initialize curator permissions

## Usage Guide

### For Artists: Creating a Project

1. **Prepare Your Proposal**
   - Craft a compelling concept title (minimum 8 characters)
   - Write a detailed artistic statement (minimum 20 characters)
   - Calculate your total budget needs
   - Plan 1-5 showcase milestones

2. **Submit Proposal**
   ```clarity
   (contract-call? .PaletteHaus propose-artistic-project 
       "Digital Renaissance" 
       "Exploring the intersection of classical art and digital media through interactive installations"
       u50000000  ;; 500 STX total budget
       u3)        ;; 3 showcases
   ```

3. **Design Showcases**
   ```clarity
   (contract-call? .PaletteHaus design-art-showcase
       u1                    ;; project-id
       u0                    ;; first showcase
       u15000000            ;; 150 STX for this milestone
       "Interactive digital painting installation")
   ```

4. **Submit Documentation**
   ```clarity
   (contract-call? .PaletteHaus submit-artwork-documentation
       u1                    ;; project-id
       u0                    ;; showcase-id
       "ipfs://QmX... - Installation photos and interactive demo")
   ```

### For Patrons: Supporting Projects

1. **Review Project Details**
   ```clarity
   (contract-call? .PaletteHaus get-artistic-project u1)
   ```

2. **Provide Support**
   ```clarity
   (contract-call? .PaletteHaus provide-patron-support
       u1              ;; project-id
       true            ;; support (true) or criticize (false)
       u500000000)     ;; pledge amount (500 STX)
   ```

3. **Check Project Status**
   ```clarity
   (contract-call? .PaletteHaus get-project-verdict u1)
   ```

### For Curators: Managing Quality

1. **Review Completed Showcases**
   ```clarity
   (contract-call? .PaletteHaus get-art-showcase u1 u0)
   ```

2. **Approve Milestone Completion**
   ```clarity
   (contract-call? .PaletteHaus approve-showcase-completion u1 u0)
   ```

## Functions Reference

### Public Functions

#### `propose-artistic-project`
Creates a new artistic project proposal
- **Parameters**: concept-title, artistic-statement, total-budget, showcase-count
- **Returns**: project-id on success
- **Permissions**: Any user

#### `design-art-showcase`
Defines individual showcase milestones for a project
- **Parameters**: project-id, showcase-id, budget-allocation, showcase-vision
- **Returns**: success boolean
- **Permissions**: Project artist only

#### `provide-patron-support`
Allows patrons to pledge support or criticism for projects
- **Parameters**: project-id, support-project, pledge-amount
- **Returns**: success boolean
- **Permissions**: Any user (except duplicates)

#### `submit-artwork-documentation`
Artists submit proof of completed showcase work
- **Parameters**: project-id, showcase-id, documentation
- **Returns**: success boolean
- **Permissions**: Project artist only

#### `approve-showcase-completion`
Curator approval for milestone completion and fund release
- **Parameters**: project-id, showcase-id
- **Returns**: success boolean
- **Permissions**: Chief curator only

### Read-Only Functions

#### `get-artistic-project`
Retrieves complete project information
- **Parameters**: project-id
- **Returns**: project data or none

#### `get-art-showcase`
Gets specific showcase milestone details
- **Parameters**: project-id, showcase-id
- **Returns**: showcase data or none

#### `get-patron-support`
Retrieves patron's support details for a project
- **Parameters**: project-id, patron
- **Returns**: support data or none

#### `get-project-verdict`
Determines current project approval status
- **Parameters**: project-id
- **Returns**: "COMMISSIONED", "DECLINED", or "EXHIBITION_ACTIVE"

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u400 | ERR_CURATOR_ONLY | Action requires curator permissions |
| u401 | ERR_INVALID_PROJECT | Project ID doesn't exist |
| u402 | ERR_DUPLICATE_PATRONAGE | Patron already supported this project |
| u403 | ERR_INSUFFICIENT_PLEDGE | Pledge below minimum requirement |
| u404 | ERR_EXHIBITION_CLOSED | Exhibition period has ended |
| u405 | ERR_SHOWCASE_INVALID | Invalid showcase ID or state |
| u406 | ERR_PROJECT_NOT_COMMISSIONED | Project not approved for funding |
| u407 | ERR_INVALID_BUDGET | Budget outside acceptable range |
| u408 | ERR_INVALID_SHOWCASE_COUNT | Too many or too few showcases |
| u409 | ERR_INVALID_CONCEPT | Concept title too short |
| u410 | ERR_INVALID_STATEMENT | Artistic statement too short |

## Security Considerations

### Fund Safety
- All patron pledges are held in contract escrow
- Funds are only released upon curator approval of completed milestones
- Artists cannot access funds without demonstrating progress

### Access Control
- Chief curator role is immutable and set at deployment
- Only project artists can modify their own projects
- Patron support is immutable once submitted

### Validation
- All inputs are validated for length, format, and range
- Project budgets are capped to prevent excessive requests
- Showcase counts are limited to prevent spam

### Economic Security
- Minimum pledge requirements prevent spam attacks
- Approval thresholds ensure genuine community support
- Progressive fund release reduces artist risk
