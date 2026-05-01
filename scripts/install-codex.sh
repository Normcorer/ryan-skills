#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
target_root="${HOME}/.agents/skills"
mode="copy"
force="false"

require_value() {
  local option="$1"
  local value="${2:-}"

  if [[ -z "$value" || "$value" == --* ]]; then
    echo "Missing value for $option" >&2
    exit 1
  fi

  printf '%s' "$value"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --repo-root)
      repo_root="$(require_value "$1" "${2:-}")"
      shift 2
      ;;
    --target-root)
      target_root="$(require_value "$1" "${2:-}")"
      shift 2
      ;;
    --mode)
      mode="$(require_value "$1" "${2:-}")"
      shift 2
      ;;
    --force)
      force="true"
      shift
      ;;
    *)
      echo "Unknown argument: $1" >&2
      exit 1
      ;;
  esac
done

if [[ "$mode" != "copy" && "$mode" != "link" ]]; then
  echo "Invalid mode: $mode. Expected 'copy' or 'link'." >&2
  exit 1
fi

skills_root="$repo_root/skills"
if [[ ! -d "$skills_root" ]]; then
  echo "Skills root not found: $skills_root" >&2
  exit 1
fi

mkdir -p "$target_root"

found_any="false"
while IFS= read -r -d '' skill_dir; do
  found_any="true"
  skill_name="$(basename "$skill_dir")"
  target_path="$target_root/$skill_name"

  if [[ -e "$target_path" ]]; then
    if [[ "$force" != "true" ]]; then
      echo "Target already exists: $target_path. Re-run with --force to replace it." >&2
      exit 1
    fi

    rm -rf "$target_path"
  fi

  if [[ "$mode" == "link" ]]; then
    ln -s "$skill_dir" "$target_path"
  else
    cp -R "$skill_dir" "$target_path"
  fi

  echo "Installed $skill_name -> $target_path"
done < <(find "$skills_root" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)

if [[ "$found_any" != "true" ]]; then
  echo "No skills found under: $skills_root" >&2
  exit 1
fi

echo "Codex skills install completed."
