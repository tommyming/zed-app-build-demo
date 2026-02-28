#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=common.sh
source "$SCRIPT_DIR/common.sh"

require_command xcodebuild
require_command xcrun
require_command ruby

warn() {
  printf 'warning: %s\n' "$*" >&2
}

project=""
scheme=""
bundle_id=""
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
    --bundle-id)
      bundle_id="${2:-}"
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
ensure_non_empty "$bundle_id" "--bundle-id"
ensure_non_empty "$configuration" "--configuration"
ensure_non_empty "$derived_data" "--derived-data"

project="$(resolve_path "$project")"
derived_data="$(resolve_path "$derived_data")"

ensure_path_exists "$project"
ensure_scheme_exists "$project" "$scheme"
mkdir -p "$derived_data"

udid="$(select_simulator_udid)"
log "Booting simulator: $udid"
boot_simulator "$udid"

log "Building app for simulator"
xcodebuild \
  -project "$project" \
  -scheme "$scheme" \
  -configuration "$configuration" \
  -destination "id=$udid" \
  -derivedDataPath "$derived_data" \
  CODE_SIGNING_ALLOWED=NO \
  build

app_path="$derived_data/Build/Products/${configuration}-iphonesimulator/${scheme}.app"
if [[ ! -d "$app_path" ]]; then
  app_path="$(find "$derived_data/Build/Products" -maxdepth 2 -type d -name "${scheme}.app" | head -n 1 || true)"
fi

[[ -n "$app_path" ]] || die "Unable to find built app bundle for scheme '$scheme'."
[[ -d "$app_path" ]] || die "Built app bundle does not exist: $app_path"

log "Installing app: $app_path"
xcrun simctl install "$udid" "$app_path"

log "Launching app bundle id: $bundle_id"
launch_output="$(xcrun simctl launch "$udid" "$bundle_id")"
printf '%s\n' "$launch_output"

log "Streaming simulator logs for process '$scheme' (Ctrl+C to stop log streaming)."
if ! xcrun simctl spawn "$udid" log stream --style compact --level debug --predicate "process == \"$scheme\""; then
  warn "Failed to attach live log stream. The app may still be running."
fi
