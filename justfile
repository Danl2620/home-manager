# Home Manager tasks. Run `just` to list them.

# Name of the homeConfigurations entry in flake.nix (defaults to $USER)
config := env("HM_CONFIG", env("USER"))
flake := justfile_directory() + "#" + config

[private]
default:
    @just --list

# Build and activate the configuration
switch *args:
    home-manager switch --flake {{flake}} {{args}}

# Build without activating (leaves ./result)
build *args:
    home-manager build --flake {{flake}} {{args}}

# Build, then show package changes vs. the current generation
diff: build
    nix store diff-closures "$(home-manager generations | head -1 | awk '{print $7}')" ./result

# Evaluate the flake and run its checks
check:
    nix flake check

# Format all nix files with the flake formatter (alejandra)
fmt:
    nix fmt .

# Update all flake inputs, or just the named ones
update *inputs:
    nix flake update {{inputs}}

# Update inputs, then show what would change
upgrade: update diff

# Show unread Home Manager news
news:
    home-manager news --flake {{flake}}

# List Home Manager generations
generations:
    home-manager generations

# Activate the previous generation
rollback:
    #!/usr/bin/env bash
    set -euo pipefail
    prev=$(home-manager generations | sed -n 2p | awk '{print $7}')
    [ -n "$prev" ] || { echo "no previous generation" >&2; exit 1; }
    echo "Activating $prev"
    "$prev/activate"

# Remove generations older than AGE, then collect garbage
gc age="-30 days":
    home-manager expire-generations "{{age}}"
    nix-collect-garbage

# Open a REPL with the flake loaded
repl:
    nix repl --expr 'builtins.getFlake "{{justfile_directory()}}"'

# Remove the build result symlink
clean:
    rm -f result
