#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
bin="${SURGE_BIN:-surge}"
action="${1:-check}"
snapshots="$root/testdata/snapshots"

if ! command -v "$bin" >/dev/null 2>&1; then
  echo "missing surge binary: $bin"
  exit 127
fi

run_case() {
  local name="$1"
  case "$name" in
    root_help)
      (cd "$root" && "$bin" run .)
      ;;
    ini_basic)
      (cd "$root" && "$bin" run . -- ini "$root/testdata/inputs/basic.ini")
      ;;
    ini_duplicate)
      (cd "$root" && "$bin" run . -- ini "$root/testdata/inputs/duplicate.ini")
      ;;
    ini_duplicate_section)
      (cd "$root" && "$bin" run . -- ini "$root/testdata/inputs/duplicate_section.ini")
      ;;
    ini_continuation)
      (cd "$root" && "$bin" run . -- ini "$root/testdata/inputs/continuation.ini")
      ;;
    env_basic)
      (cd "$root" && "$bin" run . -- env "$root/testdata/inputs/basic.env")
      ;;
    env_duplicate)
      (cd "$root" && "$bin" run . -- env "$root/testdata/inputs/duplicate.env")
      ;;
    env_inline)
      (cd "$root" && "$bin" run . -- env "$root/testdata/inputs/inline.env")
      ;;
    env_invalid)
      (cd "$root" && "$bin" run . -- env "$root/testdata/inputs/invalid.env")
      ;;
    toml_basic)
      (cd "$root" && "$bin" run . -- toml "$root/testdata/inputs/basic.toml")
      ;;
    toml_duplicate)
      (cd "$root" && "$bin" run . -- toml "$root/testdata/inputs/duplicate.toml")
      ;;
    toml_duplicate_table)
      (cd "$root" && "$bin" run . -- toml "$root/testdata/inputs/duplicate_table.toml")
      ;;
    toml_array_table)
      (cd "$root" && "$bin" run . -- toml "$root/testdata/inputs/array_table.toml")
      ;;
    toml_multiline)
      (cd "$root" && "$bin" run . -- toml "$root/testdata/inputs/multiline.toml")
      ;;
    ini_smoke)
      (cd "$root/.." && "$bin" run scribe/examples/ini_smoke.sg)
      ;;
    env_smoke)
      (cd "$root/.." && "$bin" run scribe/examples/env_smoke.sg)
      ;;
    toml_smoke)
      (cd "$root/.." && "$bin" run scribe/examples/toml_smoke.sg)
      ;;
    *)
      echo "unknown snapshot case: $name"
      return 64
      ;;
  esac
}

status=0
cases=(
  root_help
  ini_basic
  ini_duplicate
  ini_duplicate_section
  ini_continuation
  env_basic
  env_duplicate
  env_inline
  env_invalid
  toml_basic
  toml_duplicate
  toml_duplicate_table
  toml_array_table
  toml_multiline
  ini_smoke
  env_smoke
  toml_smoke
)

for name in "${cases[@]}"; do
  expected="$snapshots/$name.txt"
  tmp="$(mktemp)"

  case_status=0
  if run_case "$name" >"$tmp" 2>&1; then
    case_status=0
  else
    case_status=$?
  fi
  echo "exit_status=$case_status" >>"$tmp"

  if [[ "$action" == "update" ]]; then
    mv "$tmp" "$expected"
    echo "updated $name"
    continue
  fi

  if [[ ! -f "$expected" ]]; then
    echo "missing snapshot for $name"
    status=1
    rm -f "$tmp"
    continue
  fi

  if ! diff -u "$expected" "$tmp"; then
    echo "snapshot mismatch for $name"
    status=1
  fi
  rm -f "$tmp"
done

exit "$status"
