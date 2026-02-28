#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

log() {
  printf '[%s] %s\n' "$(date '+%H:%M:%S')" "$*"
}

die() {
  printf 'error: %s\n' "$*" >&2
  exit 1
}

require_command() {
  local command_name="$1"
  command -v "$command_name" >/dev/null 2>&1 || die "Required command not found: $command_name"
}

default_derived_data_path() {
  printf '%s/.build/DerivedData\n' "$REPO_ROOT"
}

ensure_file_exists() {
  local file_path="$1"
  [[ -f "$file_path" ]] || die "File not found: $file_path"
}

ensure_path_exists() {
  local path_value="$1"
  [[ -e "$path_value" ]] || die "Path not found: $path_value"
}

ensure_directory_exists() {
  local dir_path="$1"
  [[ -d "$dir_path" ]] || die "Directory not found: $dir_path"
}

resolve_path() {
  local path_value="$1"
  if [[ "$path_value" = /* ]]; then
    printf '%s\n' "$path_value"
  else
    printf '%s/%s\n' "$REPO_ROOT" "$path_value"
  fi
}

ensure_non_empty() {
  local arg_value="$1"
  local arg_name="$2"
  [[ -n "$arg_value" ]] || die "Missing required flag: $arg_name"
}

ensure_scheme_exists() {
  local project_path="$1"
  local scheme_name="$2"

  if ! xcodebuild -list -project "$project_path" 2>/dev/null | grep -Eq "^[[:space:]]*$scheme_name$"; then
    die "Scheme '$scheme_name' not found in project '$project_path'."
  fi
}

list_available_iphone_simulators() {
  local json_output
  if ! json_output="$(xcrun simctl list devices available --json 2>/dev/null)"; then
    return 0
  fi

  printf '%s\n' "$json_output" | ruby -rjson -e '
    data = JSON.parse(STDIN.read)
    devices = data.fetch("devices", {})
    rows = []

    devices.each do |runtime, runtime_devices|
      next unless runtime.include?("SimRuntime.iOS")

      runtime_devices.each do |device|
        next unless device["isAvailable"]
        name = device["name"].to_s
        next unless name.include?("iPhone")

        runtime_name = runtime.sub("com.apple.CoreSimulator.", "")
        rows << [name, device["udid"], device["state"], runtime_name]
      end
    end

    rows.sort_by! { |name, _udid, _state, runtime_name| [runtime_name, name] }
    rows.reverse_each { |row| puts row.join("\t") }
  ' 2>/dev/null || true
}

select_simulator_udid() {
  local options=()
  local line

  while IFS= read -r line; do
    [[ -n "$line" ]] && options+=("$line")
  done < <(list_available_iphone_simulators)

  (( ${#options[@]} > 0 )) || die "No available iPhone simulators found. Open Xcode and install an iOS simulator runtime first."

  local name udid state runtime
  local booted_udids=()
  local booted_labels=()
  for option in "${options[@]}"; do
    IFS=$'\t' read -r name udid state runtime <<< "$option"
    if [[ "$state" == "Booted" ]]; then
      booted_udids+=("$udid")
      booted_labels+=("${name} (${runtime})")
    fi
  done

  if (( ${#booted_udids[@]} == 0 )); then
    printf 'Available iPhone simulators:\n' >&2
    for option in "${options[@]}"; do
      IFS=$'\t' read -r name _udid state runtime <<< "$option"
      printf '  - %s (%s) [%s]\n' "$name" "$runtime" "$state" >&2
    done
    die "No booted iPhone simulator found. Boot one in Simulator, then re-run the task."
  fi

  if (( ${#booted_udids[@]} > 1 )); then
    printf "warning: Multiple booted iPhone simulators found. Using '%s'.\n" "${booted_labels[0]}" >&2
  fi

  printf '%s\n' "${booted_udids[0]}"
}

boot_simulator() {
  local udid="$1"
  xcrun simctl boot "$udid" >/dev/null 2>&1 || true
  xcrun simctl bootstatus "$udid" -b
}

assert_safe_delete_path() {
  local path_value="$1"
  [[ -n "$path_value" ]] || die "Refusing to delete an empty path."
  [[ "$path_value" == "$REPO_ROOT"/* ]] || die "Refusing to delete outside repo root: $path_value"
}
