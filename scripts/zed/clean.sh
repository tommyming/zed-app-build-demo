#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

derived_data="$(default_derived_data_path)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --derived-data)
      derived_data="${2:-}"
      shift 2
      ;;
    *)
      die "Unknown argument: $1"
      ;;
  esac
done

derived_data="$(resolve_path "$derived_data")"
assert_safe_delete_path "$derived_data"

if [[ -d "$derived_data" ]]; then
  log "Removing DerivedData: $derived_data"
  rm -rf "$derived_data"
else
  log "DerivedData path does not exist; nothing to clean: $derived_data"
fi
