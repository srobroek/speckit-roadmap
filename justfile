default:
    @just --list

# Run the full test suite: bash (Bats), cross-platform parity (Bats), PowerShell (Pester), manifest
test: test-shell test-powershell test-manifest

# The Linux CI lane: Bats for load-config plus the bash/PowerShell parity suite
test-shell: test-bash test-parity

# Bash unit tests for load-config (Bats)
test-bash:
    bats tests/bash/load-config.bats

# Cross-platform JSON parity (bash vs PowerShell) — requires pwsh
test-parity:
    bats tests/parity/parity.bats

# PowerShell unit tests for load-config (Pester) — skipped if pwsh absent
test-powershell:
    @command -v pwsh >/dev/null 2>&1 && \
        pwsh -NoProfile -File tests/powershell/run-pester.ps1 \
        || echo "pwsh not found — skipping Pester (runs in CI on Windows)"

# Specify 1.0 manifest compatibility: install the extension into a clean project
test-manifest:
    #!/usr/bin/env bash
    set -euo pipefail
    uv tool install --from git+https://github.com/github/spec-kit.git specify-cli
    export PATH="$(uv tool dir --bin):$PATH"
    repo="$PWD"
    project="$(mktemp -d)"
    cd "$project"
    git init
    specify init --here --force --non-interactive --ignore-agent-tools --integration codex
    specify extension add "$repo" --dev
    specify extension list | grep -F "Status: Enabled"

# Project-wide checks that take no file list. The shared lint.yml runs this recipe after prek.
check:
    bash -n scripts/bash/load-config.sh

# Lint and format
lint:
    pre-commit run --all-files

# Build
build:
    @echo "TODO: configure build command"

# Start dev server
dev:
    @echo "TODO: configure dev command"

# Clean build artifacts
clean:
    @echo "TODO: configure clean command"
