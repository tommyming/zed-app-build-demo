#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

require_command xcodebuild
require_command xcrun
require_command ruby

project=""
scheme=""
derived_data="$(default_derived_data_path)"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --project)
      project="${2:-}"
      shift 2
      ;;
    --scheme)
      scheme="${2:-}"
      shift 2
      ;;
    --derived-data)
      derived_data="${2:-}"
      shift 2
      ;;
    *)
      die "Unknown argument: $1"
      ;;
  esac
done

ensure_non_empty "$project" "--project"
ensure_non_empty "$scheme" "--scheme"
ensure_non_empty "$derived_data" "--derived-data"

project="$(resolve_path "$project")"
derived_data="$(resolve_path "$derived_data")"

ensure_path_exists "$project"
ensure_scheme_exists "$project" "$scheme"
mkdir -p "$derived_data"

udid="$(select_simulator_udid)"
log "Booting simulator: $udid"
boot_simulator "$udid"

log "Running unit tests for '$scheme'"
xcodebuild \
  -project "$project" \
  -scheme "$scheme" \
  -destination "id=$udid" \
  -derivedDataPath "$derived_data" \
  CODE_SIGNING_ALLOWED=NO \
  test
