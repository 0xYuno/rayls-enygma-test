#!/bin/bash
# Runs Rayls' own circuit tests. Needs Go 1.26.2, git, internet access to GitHub and the Go module proxy.
set -e
export GIT_LFS_SKIP_SMUDGE=1
git clone https://github.com/raylsnetwork/rayls-sovereign-gnark-api.git
cd rayls-sovereign-gnark-api && git checkout be20e7fb1fcbafccbc5450d0b5900e27c2e53788
go test -v ./pkg/circuits/... ./primitives/
