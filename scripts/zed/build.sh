#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

require_command xcodebuild

project=""
scheme=""
configuration="Debug"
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
    --configuration)
      configuration="${2:-}"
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
ensure_non_empty "$configuration" "--configuration"
ensure_non_empty "$derived_data" "--derived-data"

project="$(resolve_path "$project")"
derived_data="$(resolve_path "$derived_data")"

ensure_path_exists "$project"
ensure_scheme_exists "$project" "$scheme"
mkdir -p "$derived_data"

log "Building '$scheme' ($configuration)"
log "Project: $project"
log "DerivedData: $derived_data"

xcodebuild \
  -project "$project" \
  -scheme "$scheme" \
  -configuration "$configuration" \
  -destination "generic/platform=iOS Simulator" \
  -derivedDataPath "$derived_data" \
  CODE_SIGNING_ALLOWED=NO \
  build
