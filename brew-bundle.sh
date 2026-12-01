#!/bin/bash
# Run `brew bundle` against the shared Brewfile plus this machine's Brewfile.<machine>.
# The machine type comes from chezmoi (`machine` in ~/.config/chezmoi/chezmoi.toml).
#
# Usage: ./brew-bundle.sh                  # install
#        ./brew-bundle.sh check
#        ./brew-bundle.sh cleanup [--force]
set -euo pipefail

repo_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
machine="$(chezmoi execute-template '{{ .machine }}')"
machine_file="$repo_dir/Brewfile.$machine"

if [[ ! -f "$machine_file" ]]; then
  echo "error: $machine_file not found (machine type: '$machine')" >&2
  exit 1
fi

# Both files go through one stream so `cleanup` sees the full list and never
# removes packages that are only listed in the other file.
cat "$repo_dir/Brewfile" "$machine_file" | brew bundle "${@:-install}" --file=-
