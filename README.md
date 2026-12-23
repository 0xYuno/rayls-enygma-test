# Rayls Enygma: circuit tests and an audit-key check

23 December 2026. Two independent checks against Rayls' own published code.
**No Sovereign network, relayer or CTS was run; this is not a security audit.**

## 1. Circuit tests — `circuits/`
Ran the published zero-knowledge circuit and primitive tests
(`rayls-sovereign-gnark-api` `be20e7fb1fcbafccbc5450d0b5900e27c2e53788`). All 119 tests and subtests passed, including
rejection of an amount above balance, a negative amount to another member, and a
mismatched debit.

In the six-member transfer circuit, amounts and the sender's position in the set are
private; the anonymity set, public keys, nullifier, block number and message tags are
public. I found no auditor key or ciphertext among the circuit's inputs.

## 2. Audit key registration — `audit-manager/`
Followed up on that by reading and testing `AuditManagerV1`
(`rayls-sovereign-contracts` `ed8863885c8ed5d5d317d47a34c063907192687a`), the contract where a relayer registers an
auditor's encrypted view key. Rayls' own access-control tests passed: only
`ParticipantStorageV1` can call `setAuditInfo`. I then wrote and ran a test checking
whether the contract validates the key material itself.

It does not. An empty public key, an empty ciphertext and MAC, and two keys with no
relation to each other were all accepted and stored. This is not a demonstrated
vulnerability: Solidity cannot verify off-chain cryptographic correctness like this
on its own. That check, if it exists, lives in relayer or CTS code I did not review.

## Not verified
- No Sovereign network, proof generation, relayer or CTS were run.
- Whether a bad registration could reach this contract in practice.
- Whether an auditor can read but not spend, or what a Hub participant can observe.
- Passing tests are not a security audit.

## Steps to reproduce
```bash
cd circuits && bash run.sh          # needs Go 1.26.2, git
cd ../audit-manager && bash run.sh  # needs Foundry (forge), solc 0.8.24
```
Not replayed on a clean machine.
