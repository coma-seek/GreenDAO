# GreenDAO

A decentralized autonomous organization (DAO) smart contract for managing sustainability policies through democratic governance on the Stacks blockchain. GreenDAO enables members to propose, vote on, and adopt environmental and sustainability initiatives in a transparent and decentralized manner.

## Overview

GreenDAO is a governance framework built with Clarity smart contracts that allows communities to collectively decide on sustainability policies. The platform implements a democratic voting system with quorum requirements and approval thresholds to ensure meaningful participation and consensus.

## Features

- **Democratic Governance**: Member-based voting system for policy decisions
- **Policy Proposal System**: Members can create and submit sustainability policy proposals
- **Transparent Voting**: On-chain voting with clear yes/no positions
- **Quorum Requirements**: 30% member participation required for valid votes
- **Approval Threshold**: 66% approval needed for policy adoption
- **Time-Limited Voting**: 10-day voting periods for all proposals
- **Member Management**: Owner-controlled membership administration
- **Policy Tracking**: Complete history of proposed and adopted policies
- **Vote Verification**: Prevents double voting and ensures member-only participation

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Epoch**: Latest
- **Contract Name**: GreenDAO

### Governance Parameters

| Parameter | Value | Description |
|-----------|-------|-------------|
| Voting Period | 1440 blocks | Approximately 10 days (assuming 10 min/block) |
| Quorum Percentage | 30% | Minimum member participation required |
| Approval Threshold | 66% | Minimum approval votes needed to pass |

### Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | ERR_UNAUTHORIZED | Caller lacks required permissions |
| u101 | ERR_NOT_MEMBER | Address is not a DAO member |
| u102 | ERR_ALREADY_MEMBER | Address is already a member |
| u103 | ERR_POLICY_NOT_FOUND | Policy ID does not exist |
| u104 | ERR_POLICY_EXPIRED | Voting period has ended |
| u105 | ERR_POLICY_ALREADY_EXECUTED | Policy already finalized |
| u106 | ERR_ALREADY_VOTED | Member already voted on this policy |
| u107 | ERR_INVALID_VOTE | Invalid vote submission |
| u108 | ERR_VOTING_PERIOD_ACTIVE | Cannot execute while voting is active |
| u109 | ERR_QUORUM_NOT_REACHED | Insufficient voter participation |
| u110 | ERR_INSUFFICIENT_VOTES | Insufficient approval votes |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GreenDAO
```

2. Navigate to the contract directory:
```bash
cd GreenDAO_contract
```

3. Install dependencies:
```bash
npm install
```

4. Run tests with Clarinet:
```bash
clarinet test
```

5. Start a local development environment:
```bash
clarinet integrate
```

## Usage Examples

### Member Management

#### Adding a Member (Owner Only)
```clarity
(contract-call? .GreenDAO add-member 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Removing a Member (Owner Only)
```clarity
(contract-call? .GreenDAO remove-member 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Checking Membership
```clarity
(contract-call? .GreenDAO is-member 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### Getting Member Count
```clarity
(contract-call? .GreenDAO get-member-count)
```

### Policy Proposal Workflow

#### 1. Create a Policy Proposal
```clarity
(contract-call? .GreenDAO create-policy
    "Renewable Energy Initiative"
    "Transition community facilities to 100% renewable energy sources within 24 months"
    "Energy")
```

#### 2. Vote on a Policy
```clarity
;; Vote yes
(contract-call? .GreenDAO vote-on-policy u0 true)

;; Vote no
(contract-call? .GreenDAO vote-on-policy u0 false)
```

#### 3. Execute Policy After Voting Period
```clarity
(contract-call? .GreenDAO execute-policy u0)
```

### Query Functions

#### Get Policy Details
```clarity
(contract-call? .GreenDAO get-policy u0)
```

#### Get Voting Results
```clarity
(contract-call? .GreenDAO get-voting-results u0)
```

#### Check Policy Status
```clarity
(contract-call? .GreenDAO get-policy-status u0)
```

#### Verify Policy Adoption
```clarity
(contract-call? .GreenDAO is-policy-adopted u0)
```

#### Get Total Policy Count
```clarity
(contract-call? .GreenDAO get-policy-count)
```

#### Get Individual Vote
```clarity
(contract-call? .GreenDAO get-vote u0 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### Member Management

**add-member**
```clarity
(define-public (add-member (new-member principal)))
```
Adds a new member to the DAO. Only callable by contract owner.
- Parameters: `new-member` - Principal address to add
- Returns: `(ok true)` on success
- Errors: `ERR_UNAUTHORIZED`, `ERR_ALREADY_MEMBER`

**remove-member**
```clarity
(define-public (remove-member (member principal)))
```
Removes a member from the DAO. Only callable by contract owner. Cannot remove owner.
- Parameters: `member` - Principal address to remove
- Returns: `(ok true)` on success
- Errors: `ERR_UNAUTHORIZED`, `ERR_NOT_MEMBER`

#### Policy Management

**create-policy**
```clarity
(define-public (create-policy
    (title (string-ascii 100))
    (description (string-ascii 500))
    (category (string-ascii 50))))
```
Creates a new policy proposal. Only members can create proposals.
- Parameters:
  - `title` - Policy title (max 100 characters)
  - `description` - Policy description (max 500 characters)
  - `category` - Policy category (max 50 characters)
- Returns: `(ok policy-id)` - The ID of the created policy
- Errors: `ERR_NOT_MEMBER`

**vote-on-policy**
```clarity
(define-public (vote-on-policy (policy-id uint) (vote-yes bool)))
```
Cast a vote on an active policy proposal. One vote per member per policy.
- Parameters:
  - `policy-id` - ID of the policy to vote on
  - `vote-yes` - true for yes, false for no
- Returns: `(ok true)` on success
- Errors: `ERR_NOT_MEMBER`, `ERR_POLICY_NOT_FOUND`, `ERR_POLICY_EXPIRED`, `ERR_ALREADY_VOTED`

**execute-policy**
```clarity
(define-public (execute-policy (policy-id uint)))
```
Finalizes a policy after the voting period ends. Checks quorum and approval threshold.
- Parameters: `policy-id` - ID of the policy to execute
- Returns: `(ok passed)` - true if policy passed, false otherwise
- Errors: `ERR_POLICY_NOT_FOUND`, `ERR_VOTING_PERIOD_ACTIVE`, `ERR_POLICY_ALREADY_EXECUTED`, `ERR_QUORUM_NOT_REACHED`

### Read-Only Functions

**is-member**
```clarity
(define-read-only (is-member (address principal)))
```
Check if an address is a DAO member.
- Returns: `(ok true)` if member, `(ok false)` otherwise

**get-member-count**
```clarity
(define-read-only (get-member-count))
```
Get the total number of DAO members.
- Returns: `(ok uint)` - Total member count

**get-policy**
```clarity
(define-read-only (get-policy (policy-id uint)))
```
Retrieve complete policy details.
- Returns: `(ok (optional policy))` - Policy data or none

**get-vote**
```clarity
(define-read-only (get-vote (policy-id uint) (voter principal)))
```
Get a specific member's vote on a policy.
- Returns: `(ok (optional {vote: bool}))` - Vote data or none

**is-policy-adopted**
```clarity
(define-read-only (is-policy-adopted (policy-id uint)))
```
Check if a policy was adopted.
- Returns: `(ok bool)` - true if adopted, false otherwise

**get-policy-count**
```clarity
(define-read-only (get-policy-count))
```
Get total number of policies created.
- Returns: `(ok uint)` - Total policy count

**get-policy-status**
```clarity
(define-read-only (get-policy-status (policy-id uint)))
```
Get current status of a policy.
- Returns: `(ok string)` - "active", "ended", or "executed"
- Errors: `ERR_POLICY_NOT_FOUND`

**get-voting-results**
```clarity
(define-read-only (get-voting-results (policy-id uint)))
```
Get comprehensive voting results for a policy.
- Returns: Object containing:
  - `yes-votes` - Number of yes votes
  - `no-votes` - Number of no votes
  - `total-votes` - Total votes cast
  - `quorum-reached` - Whether quorum was met
  - `approval-met` - Whether approval threshold was met
- Errors: `ERR_POLICY_NOT_FOUND`

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Deploy the contract (automatic in console mode)

3. Interact with the contract using the usage examples above

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/?chain=testnet)

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with your configuration

2. Ensure thorough testing has been completed

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify deployment on [Stacks Explorer](https://explorer.stacks.co/)

**Important**: Mainnet deployments are permanent. Ensure comprehensive testing on devnet and testnet before deploying to mainnet.

## Security Notes

### Access Control
- Only the contract owner can add or remove members
- The contract owner cannot be removed from the DAO
- Only members can create policy proposals and vote
- Each member can vote only once per policy

### Voting Integrity
- Voting periods are fixed at contract deployment (1440 blocks)
- Votes cannot be changed once cast
- Policies cannot be executed until the voting period ends
- Quorum and approval thresholds are enforced before execution

### Best Practices
1. **Test Thoroughly**: Use devnet and testnet environments before mainnet deployment
2. **Verify Members**: Carefully manage member additions to maintain governance integrity
3. **Monitor Proposals**: Regularly review active proposals and voting activity
4. **Time Awareness**: Account for block time variability on Stacks blockchain
5. **Gas Fees**: Consider STX transaction fees for all operations

### Known Limitations
- Member count affects quorum calculation; removing members may invalidate active votes
- No mechanism to extend voting periods once started
- No vote delegation or proxy voting functionality
- Policy execution does not automatically implement changes (requires manual follow-through)

### Audit Status
This contract has not undergone a formal security audit. Use at your own risk and conduct your own security review before deploying to mainnet.

## Project Structure

```
GreenDAO/
├── README.md
└── GreenDAO_contract/
    ├── Clarinet.toml          # Clarinet configuration
    ├── package.json           # Node.js dependencies
    ├── tsconfig.json          # TypeScript configuration
    ├── contracts/
    │   └── GreenDAO.clar      # Main contract file
    ├── settings/
    │   ├── Devnet.toml        # Development network settings
    │   ├── Testnet.toml       # Testnet settings
    │   └── Mainnet.toml       # Mainnet settings
    └── .vscode/
        ├── settings.json      # VS Code settings
        └── tasks.json         # VS Code tasks
```

## Contributing

Contributions are welcome! Please follow these guidelines:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is open source. Please review the license file for usage terms and conditions.

## Support

For issues, questions, or contributions, please open an issue in the repository issue tracker.

## Acknowledgments

Built with Clarity for the Stacks blockchain, leveraging the security and reliability of the Bitcoin network through Stacks' unique Proof of Transfer consensus mechanism.
