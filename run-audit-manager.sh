#!/bin/bash
# Needs Foundry (forge) and solc 0.8.24. Run from a fresh checkout of rayls-sovereign-contracts.
set -e
git clone https://github.com/raylsnetwork/rayls-sovereign-contracts.git
cd rayls-sovereign-contracts && git checkout ed8863885c8ed5d5d317d47a34c063907192687a
cp ../MyAuditKeyValidity.t.sol src/test/unit/security/
forge install --no-commit
forge test --match-path "*AuditManager*" --match-path "*MyAuditKeyValidity*" -vv
