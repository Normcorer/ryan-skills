#!/usr/bin/env bash
set -euo pipefail

readonly VALID_EXIT_CODE=0
readonly INVALID_EXIT_CODE=1

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
validator="$repo_root/scripts/validate-skills.sh"
fixtures_root="$repo_root/tests/fixtures"

normalize_output() {
  tr -d '[:space:]'
}

invoke_validation_scenario() {
  local name="$1"
  local expected_exit_code="$2"
  local expected_output="$3"
  local fixture_path="$fixtures_root/$name"
  local captured
  local actual_exit_code
  local normalized_output
  local normalized_expected

  set +e
  captured="$(bash "$validator" "$fixture_path" 2>&1)"
  actual_exit_code="$?"
  set -e

  if [[ "$actual_exit_code" -ne "$expected_exit_code" ]]; then
    printf '[%s] Expected exit code %s, got %s. Output: %s\n' \
      "$name" "$expected_exit_code" "$actual_exit_code" "$captured" >&2
    exit "$INVALID_EXIT_CODE"
  fi

  normalized_output="$(printf '%s' "$captured" | normalize_output)"
  normalized_expected="$(printf '%s' "$expected_output" | normalize_output)"

  if [[ "$normalized_output" != *"$normalized_expected"* ]]; then
    printf "[%s] Output did not contain expected text '%s'. Output: %s\n" \
      "$name" "$expected_output" "$captured" >&2
    exit "$INVALID_EXIT_CODE"
  fi
}

invoke_validation_scenario "valid-repo" "$VALID_EXIT_CODE" "Validation passed"
invoke_validation_scenario "missing-skill-file" "$INVALID_EXIT_CODE" "SKILL.md"
invoke_validation_scenario "name-mismatch" "$INVALID_EXIT_CODE" "frontmatter name"
invoke_validation_scenario "missing-reference" "$INVALID_EXIT_CODE" "references/api.md"

echo "All validation scenarios passed."
