#!/usr/bin/env bash

######################################
# Post-install script for ikta-nix
# Installs user-global npm packages
# (used instead of packaging them in Nix)
#######################################

set -uo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

NPM_PREFIX="${NPM_PREFIX:-$HOME/.npm-global}"

# Global packages to install. Edit this list, or override at runtime:
#   ./install-npm-globals.sh forgecad@1.0.0
PACKAGES=(
  "@openai/codex"
  "@opencode/cli"
  "electrobun"
  "forgecad"
)

print_header() {
  echo -e "${GREEN}==> ${1}${NC}"
}

print_error() {
  echo -e "${RED}Error: ${1}${NC}"
}

print_header "Checking Node.js / npm"

if ! command -v node &>/dev/null || ! command -v npm &>/dev/null; then
  print_error "node and/or npm not found."
  echo -e "${YELLOW}Rebuild the system first (nodejs is in hosts/<host>/host-packages.nix):${NC}"
  echo "  sudo nixos-rebuild switch --flake .#\$(hostname)"
  echo -e "${YELLOW}Or run this script in a temporary shell:${NC}"
  echo "  nix-shell -p nodejs --run ./install-npm-globals.sh"
  exit 1
fi

echo -e "node: $(node --version)"
echo -e "npm:  $(npm --version)"

print_header "Configuring npm prefix ($NPM_PREFIX)"

mkdir -p "$NPM_PREFIX/bin"
npm config set prefix "$NPM_PREFIX"
export PATH="$NPM_PREFIX/bin:$PATH"

if ! grep -qF ".npm-global/bin" "$HOME/.zshrc-personal" 2>/dev/null; then
  echo -e "${YELLOW}Note:${NC} add this to your shell rc if it is not already present:"
  echo "  export PATH=\"\$PATH:$NPM_PREFIX/bin\""
fi

print_header "Installing global packages"

if [ "$#" -gt 0 ]; then
  PACKAGES=("$@")
fi

# opencode-ai is the legacy package name; it and @opencode/cli both ship an
# `opencode` binary, so keeping both installed leaves a broken/conflicting
# symlink in $NPM_PREFIX/bin.
if npm ls -g --depth=0 opencode-ai &>/dev/null; then
  echo -e "${CYAN}-> removing legacy opencode-ai${NC}"
  npm uninstall -g opencode-ai
fi

failed=()
for pkg in "${PACKAGES[@]}"; do
  echo -e "${CYAN}-> ${pkg}${NC}"
  if ! npm install -g "$pkg"; then
    failed+=("$pkg")
  fi
done

echo
print_header "Summary"
if [ "${#failed[@]}" -eq 0 ]; then
  echo -e "${GREEN}All packages installed successfully:${NC}"
  printf '  %s\n' "${PACKAGES[@]}"
else
  print_error "Some packages failed to install:"
  printf '  %s\n' "${failed[@]}"
  exit 1
fi
