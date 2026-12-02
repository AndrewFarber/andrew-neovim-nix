# Tools come from the dev shell: `nix develop`, or prefix with `nix develop -c`.

# List available recipes
default:
    @just --list

# Check formatting, anti-patterns, dead code and workflows
lint:
    nixfmt --check $(git ls-files '*.nix')
    statix check .
    deadnix --fail .
    stylua --check config tests
    actionlint

# Format all Nix and Lua files
fmt:
    nixfmt $(git ls-files '*.nix')
    stylua config tests

# Evaluate the flake for every supported system
check:
    nix flake check --all-systems --no-build

# Fast tests (tests/spec): startup, keymaps, compat. Part of `nix flake check`
test:
    nix flake check -L

# Integration tests (tests/integration): find, run and debug tests in each
# fixture project. Slower; one language, or all: python, go, typescript, rust
test-integration lang="all":
    #!/usr/bin/env bash
    set -euo pipefail
    if [ "{{ lang }}" = all ]; then langs="python go typescript rust"; else langs="{{ lang }}"; fi
    for l in $langs; do
      echo "== $l"
      nix build --no-link -L ".#tests.integration.$l"
    done

# Build the package for this machine (creates ./result)
build:
    nix build -L

# Launch the packaged Neovim
[positional-arguments]
run *args:
    nix run . -- "$@"

# Bump nixpkgs in flake.lock
update-lock:
    nix flake update nixpkgs
    git diff --stat flake.lock
