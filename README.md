# Ipex

## Overview

**Ipex** (Intellectual Property Exchange) is a decentralized smart contract for managing, protecting, and monetizing intellectual property (IP) rights on the Stacks blockchain. It empowers creators to register their works, define licensing terms, distribute royalties, and transparently track content usage through immutable blockchain records.

---

## Key Features

### 1. **Intellectual Property Registration**

Creators can register their original works by submitting:

* Title, description, and content type (e.g., music, image, text, code)
* A hashed fingerprint of the content for verification
* Optional expiry date and public-domain status
  Each registration automatically assigns ownership to the creator and issues a unique `work-id`.

---

### 2. **NFT Integration**

Each registered work can optionally be linked to an NFT:

* Connects IP rights with blockchain-based digital tokens
* Facilitates ownership transfer and secondary market verification

---

### 3. **Ownership and Stakeholding**

Ownership is recorded as percentages and can be fractional:

* Multiple stakeholders can share ownership of a single IP
* Each record includes acquisition details and transfer history

---

### 4. **License Template Management**

Authors can create reusable **license templates** with:

* Permitted uses (e.g., reproduction, distribution, derivative creation)
* Pricing models (free, one-time, recurring, or usage-based)
* Fee structures, duration, and territory restrictions
  Templates serve as standardized agreements for IP licensing.

---

### 5. **License Issuance (Agreements)**

Licenses can be issued to grant rights to use intellectual property:

* **Free licenses** (for open distribution)
* **Paid licenses** (with automatic STX payment handling and platform fees)
  All licenses include metadata such as:
* Grantor and grantee
* License duration
* Usage limits
* Custom terms
* Revocation status

---

### 6. **Content Usage Tracking**

Usage logs provide transparency and accountability by recording:

* Who used the content and how
* On what platform and when
* A hashed proof of evidence
* Optional linkage to a license agreement
  Every entry supports later royalty calculations and verification.

---

### 7. **Royalty Management**

Revenue from content usage or licensing is distributed automatically:

* Supports proportional payments to registered beneficiaries
* Distinguishes between license fees, royalties, and settlements
* Logs each transaction for transparency and auditability

---

### 8. **Dispute Resolution**

Creators and stakeholders can file disputes regarding IP ownership or usage:

* Each dispute includes evidence hashes and claims
* Tracks the resolution process (pending, resolved, rejected, withdrawn)
* Assigns resolvers and resolution notes

---

### 9. **Derivative Work Management**

Supports registering works derived from existing IP:

* Specifies the relationship type (e.g., adaptation, remix, translation)
* Allows creators to define royalty percentages owed to the original work

---

### 10. **Content Verification**

Authorized parties (creators or stakeholders) can verify usage records to confirm that a work was used legitimately, ensuring trust in royalty calculations and compliance checks.

---

## Core Data Structures

| Map / Variable                           | Purpose                                    |
| ---------------------------------------- | ------------------------------------------ |
| `creative-works`                         | Stores registered intellectual properties  |
| `creative-ownership`                     | Tracks fractional ownership for each work  |
| `agreement-templates`                    | Contains reusable license models           |
| `issued-agreements`                      | Records granted license agreements         |
| `content-usage-logs`                     | Logs each instance of work usage           |
| `payment-recipients`                     | Defines how royalties are split            |
| `revenue-distributions`                  | Logs royalty and fee payments              |
| `content-disputes`                       | Manages disputes over content or ownership |
| `derived-works`                          | Links original and derivative works        |
| `next-work-id`, `next-template-id`, etc. | Maintain unique sequential IDs             |

---

## Administrative Parameters

| Variable                  | Description                                 | Default          |
| ------------------------- | ------------------------------------------- | ---------------- |
| `arbitration-address`     | Address responsible for dispute arbitration | Deployer address |
| `platform-fee-percentage` | Protocol fee applied to transactions        | 2.5%             |
| `dispute-filing-fee`      | Fee required to file a dispute              | 1 STX            |

---

## Key Public Functions

| Function                     | Description                              |
| ---------------------------- | ---------------------------------------- |
| `register-creative-work`     | Registers a new IP asset                 |
| `link-digital-token-to-work` | Associates an NFT with a registered work |
| `create-agreement-template`  | Defines a reusable license model         |
| `grant-free-agreement`       | Grants a royalty-free license            |
| `grant-paid-agreement`       | Issues a license with payment            |
| `record-content-usage`       | Logs an instance of IP usage             |
| `record-usage-revenue`       | Records and distributes royalty payments |
| `verify-content-usage`       | Confirms legitimate content use          |

---

## Example Workflow

1. **Creator registers a new work** using `register-creative-work`.
2. **Optional NFT linkage** via `link-digital-token-to-work`.
3. **Create a license template** with usage terms using `create-agreement-template`.
4. **Issue a license** (free or paid) to a user or organization.
5. **Users record content usage** (broadcasts, prints, etc.).
6. **Automatic royalty calculations** are made for recorded revenue.
7. **Verification and disputes** ensure transparency and trust.

---

## Security & Validation

* Input validation for all identifiers and string lengths
* Role-based enforcement (only creators or stakeholders can manage specific works)
* Protection against invalid references (work, template, or agreement IDs)
* On-chain verification for every payment, dispute, and usage log.
