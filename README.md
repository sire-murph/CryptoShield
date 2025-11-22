# CryptoShield

A post-quantum cryptography protocol built on Stacks blockchain for tracking quantum-resistant encryption adoption, security tech migration, and crypto infrastructure evolution.

## Overview

CryptoShield is a smart contract system designed to monitor and verify the transition of organizations from traditional cryptographic systems to quantum-resistant alternatives. As quantum computing advances threaten conventional encryption methods, this protocol provides a transparent, auditable framework for tracking security migrations and infrastructure upgrades.

## Features

- **Organization Registry**: Register and manage organizations adopting quantum-resistant cryptography
- **Migration Tracking**: Monitor security technology migrations from planning to verification
- **Infrastructure Management**: Register and track quantum-resistant cryptographic implementations
- **Security Level Classification**: Four-tier security classification system (Low, Medium, High, Quantum-Resistant)
- **Verification System**: Contract owner verification for organizations and completed migrations
- **Audit Trail**: Immutable record of security transitions with optional audit hash support
- **Principal-Based Access Control**: Organization admins maintain exclusive control over their entities

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Network**: Compatible with Stacks mainnet and testnet

### Security Levels

The protocol defines four security levels:

1. **SECURITY-LEVEL-LOW** (u1): Basic cryptographic protection
2. **SECURITY-LEVEL-MEDIUM** (u2): Standard encryption methods
3. **SECURITY-LEVEL-HIGH** (u3): Advanced traditional cryptography
4. **SECURITY-LEVEL-QUANTUM-RESISTANT** (u4): Post-quantum cryptographic algorithms

### Migration Status States

Migrations progress through four distinct states:

1. **STATUS-PLANNED** (u1): Migration initiated but not started
2. **STATUS-IN-PROGRESS** (u2): Active migration underway
3. **STATUS-COMPLETED** (u3): Migration finished, awaiting verification
4. **STATUS-VERIFIED** (u4): Migration verified by contract owner

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v16 or higher)
- [Stacks Wallet](https://www.hiro.so/wallet) for mainnet/testnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CryptoShield
```

2. Install dependencies:
```bash
cd CryptoShield_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

## Usage Examples

### Register an Organization

Organizations must first register before initiating migrations:

```clarity
(contract-call? .CryptoShield register-organization "Acme Security Corp")
```

This returns a unique organization ID and sets the initial security level to LOW.

### Initiate a Security Migration

Organization admins can initiate a migration to a higher security level:

```clarity
(contract-call? .CryptoShield initiate-migration
    u1
    u4
    "Migrating to CRYSTALS-Kyber post-quantum encryption")
```

Parameters:
- `org-id`: Your organization's ID
- `target-security-level`: Desired security level (1-4)
- `description`: Migration description (max 200 characters)

### Update Migration Status

Track migration progress by updating its status:

```clarity
(contract-call? .CryptoShield update-migration-status
    u1
    u2)
```

When a migration is marked as COMPLETED (u3), the organization's security level is automatically updated.

### Register Quantum Infrastructure

Document your quantum-resistant cryptographic implementations:

```clarity
(contract-call? .CryptoShield register-quantum-infrastructure
    u1
    "CRYSTALS-Kyber"
    (some 0x1234567890abcdef...))
```

The optional audit hash can store a reference to external security audits.

### Query Organization Information

Retrieve organization details:

```clarity
(contract-call? .CryptoShield get-organization u1)
```

Or lookup by principal:

```clarity
(contract-call? .CryptoShield get-organization-by-principal tx-sender)
```

### Get Protocol Statistics

View overall protocol metrics:

```clarity
(contract-call? .CryptoShield get-protocol-stats)
```

Returns:
- Total registered organizations
- Total migrations initiated
- Total quantum-resistant systems deployed

## Contract Functions Documentation

### Public Functions

#### register-organization
```clarity
(define-public (register-organization (name (string-ascii 100))))
```
Registers a new organization in the protocol. Each principal can only register one organization.

**Parameters:**
- `name`: Organization name (max 100 ASCII characters)

**Returns:** Organization ID (uint)

**Errors:**
- `err-already-exists` (u102): Principal already has a registered organization

---

#### initiate-migration
```clarity
(define-public (initiate-migration
    (org-id uint)
    (target-security-level uint)
    (description (string-ascii 200))))
```
Initiates a new security migration for an organization.

**Parameters:**
- `org-id`: Organization identifier
- `target-security-level`: Target security level (1-4)
- `description`: Migration description (max 200 characters)

**Returns:** Migration ID (uint)

**Errors:**
- `err-not-found` (u101): Organization not found
- `err-unauthorized` (u105): Caller is not organization admin
- `err-invalid-security-level` (u104): Invalid security level specified

---

#### update-migration-status
```clarity
(define-public (update-migration-status
    (migration-id uint)
    (new-status uint)))
```
Updates the status of an existing migration. Automatically updates organization security level when status is set to COMPLETED.

**Parameters:**
- `migration-id`: Migration identifier
- `new-status`: New status value (1-4)

**Returns:** Boolean success indicator

**Errors:**
- `err-not-found` (u101): Migration not found
- `err-unauthorized` (u105): Caller is not organization admin
- `err-invalid-migration-status` (u103): Invalid status value

---

#### register-quantum-infrastructure
```clarity
(define-public (register-quantum-infrastructure
    (org-id uint)
    (algorithm-type (string-ascii 50))
    (audit-hash (optional (buff 32)))))
```
Registers quantum-resistant infrastructure for an organization.

**Parameters:**
- `org-id`: Organization identifier
- `algorithm-type`: Cryptographic algorithm name (max 50 characters)
- `audit-hash`: Optional hash reference to security audit

**Returns:** Infrastructure ID (uint)

**Errors:**
- `err-not-found` (u101): Organization not found
- `err-unauthorized` (u105): Caller is not organization admin

---

#### verify-organization
```clarity
(define-public (verify-organization (org-id uint)))
```
Verifies an organization. Contract owner only.

**Parameters:**
- `org-id`: Organization identifier

**Returns:** Boolean success indicator

**Errors:**
- `err-not-found` (u101): Organization not found
- `err-owner-only` (u100): Caller is not contract owner

---

#### verify-migration
```clarity
(define-public (verify-migration (migration-id uint)))
```
Verifies a completed migration. Contract owner only.

**Parameters:**
- `migration-id`: Migration identifier

**Returns:** Boolean success indicator

**Errors:**
- `err-not-found` (u101): Migration not found
- `err-owner-only` (u100): Caller is not contract owner
- `err-invalid-migration-status` (u103): Migration not in COMPLETED status

---

#### deactivate-infrastructure
```clarity
(define-public (deactivate-infrastructure (infra-id uint)))
```
Marks quantum infrastructure as inactive. Does not delete the record.

**Parameters:**
- `infra-id`: Infrastructure identifier

**Returns:** Boolean success indicator

**Errors:**
- `err-not-found` (u101): Infrastructure not found
- `err-unauthorized` (u105): Caller is not organization admin

### Read-Only Functions

#### get-organization
```clarity
(define-read-only (get-organization (org-id uint)))
```
Retrieves organization details by ID.

---

#### get-organization-by-principal
```clarity
(define-read-only (get-organization-by-principal (admin principal)))
```
Retrieves organization details by admin principal.

---

#### get-migration
```clarity
(define-read-only (get-migration (migration-id uint)))
```
Retrieves migration details by ID.

---

#### get-quantum-infrastructure
```clarity
(define-read-only (get-quantum-infrastructure (infra-id uint)))
```
Retrieves quantum infrastructure details by ID.

---

#### get-org-migration-count
```clarity
(define-read-only (get-org-migration-count (org-id uint)))
```
Returns the number of migrations initiated by an organization.

---

#### get-protocol-stats
```clarity
(define-read-only (get-protocol-stats))
```
Returns global protocol statistics.

---

#### is-contract-owner
```clarity
(define-read-only (is-contract-owner (caller principal)))
```
Checks if a principal is the contract owner.

---

#### get-contract-owner
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner's principal.

## Deployment Guide

### Local Development (Clarinet)

1. Check contract syntax:
```bash
clarinet check
```

2. Run in console:
```bash
clarinet console
```

3. Run test suite:
```bash
clarinet test
```

### Testnet Deployment

1. Configure your testnet deployment in `Clarinet.toml`

2. Deploy to testnet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet console --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet

2. Configure mainnet settings in `Clarinet.toml`

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract deployment on [Stacks Explorer](https://explorer.stacks.co/)

## Security Notes

### Access Control

- **Organization Admin**: Each organization has a designated admin (the principal that registered it) who can:
  - Initiate migrations
  - Update migration status
  - Register quantum infrastructure
  - Deactivate infrastructure

- **Contract Owner**: The principal that deployed the contract can:
  - Verify organizations
  - Verify completed migrations

### Best Practices

1. **Audit Hashes**: Always provide audit hashes when registering quantum infrastructure to maintain transparency and verifiability

2. **Migration Verification**: Wait for contract owner verification before considering migrations fully validated

3. **Status Progression**: Follow the natural migration status progression: PLANNED -> IN-PROGRESS -> COMPLETED -> VERIFIED

4. **Security Level Validation**: The contract enforces that security levels must be between 1 and 4

5. **Principal Management**: Protect your principal's private key - it grants full administrative control over your organization

### Known Limitations

- Organizations cannot be deleted, only deactivated through infrastructure management
- Each principal can only register one organization
- Migration history is immutable and permanent
- Security level can only be updated through completed migrations
- No built-in mechanism for transferring organization ownership

### Audit Considerations

This contract has not undergone a formal security audit. Before production deployment:

1. Conduct thorough security audits
2. Perform comprehensive testing on testnet
3. Review all access control mechanisms
4. Validate data structure integrity
5. Test edge cases and error conditions

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-found | Requested resource not found |
| u102 | err-already-exists | Resource already exists |
| u103 | err-invalid-migration-status | Invalid migration status value |
| u104 | err-invalid-security-level | Invalid security level value |
| u105 | err-unauthorized | Caller not authorized for this action |

## Data Structures

### Organizations Map
```clarity
{
    name: (string-ascii 100),
    admin: principal,
    current-security-level: uint,
    registered-at: uint,
    last-updated: uint,
    is-verified: bool
}
```

### Migrations Map
```clarity
{
    org-id: uint,
    from-security-level: uint,
    to-security-level: uint,
    status: uint,
    initiated-at: uint,
    completed-at: (optional uint),
    verified-by: (optional principal),
    description: (string-ascii 200)
}
```

### Quantum Infrastructure Map
```clarity
{
    org-id: uint,
    algorithm-type: (string-ascii 50),
    implementation-date: uint,
    security-level: uint,
    is-active: bool,
    audit-hash: (optional (buff 32))
}
```

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass before submitting PRs
2. New features include corresponding tests
3. Code follows Clarity best practices
4. Documentation is updated accordingly

## License

ISC

## Support

For issues, questions, or contributions, please open an issue in the project repository.

## Roadmap

Potential future enhancements:

- Multi-signature verification for critical migrations
- Time-locked migration commitments
- Integration with external oracle services for automated verification
- Support for migration rollback mechanisms
- Enhanced reporting and analytics functions
- Organization ownership transfer capability
