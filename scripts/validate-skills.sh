#!/usr/bin/env bash

set -euo pipefail

repo_root="${1:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
skills_root="$repo_root/skills"

if [[ ! -d "$skills_root" ]]; then
  echo "Skills root not found: $skills_root" >&2
  exit 1
fi

errors=()

while IFS= read -r -d '' skill_dir; do
  skill_name="$(basename "$skill_dir")"
  skill_file="$skill_dir/SKILL.md"

  if [[ ! -f "$skill_file" ]]; then
    errors+=("[$skill_name] Missing SKILL.md")
    continue
  fi

  content="$(cat "$skill_file")"
  if [[ ! "$content" =~ ^---($'\r'?$'\n')(.*)($'\r'?$'\n')--- ]]; then
    errors+=("[$skill_name] Missing frontmatter block")
    continue
  fi

  name="$(sed -n 's/^name:[[:space:]]*//p' "$skill_file" | head -n 1 | tr -d '"' | tr -d "'" | xargs)"
  description="$(sed -n 's/^description:[[:space:]]*//p' "$skill_file" | head -n 1 | xargs)"

  if [[ -z "$name" ]]; then
    errors+=("[$skill_name] Missing frontmatter name")
  elif [[ "$name" != "$skill_name" ]]; then
    errors+=("[$skill_name] frontmatter name '$name' does not match directory '$skill_name'")
  fi

  if [[ -z "$description" ]]; then
    errors+=("[$skill_name] Missing frontmatter description")
  fi

  while IFS= read -r ref_path; do
    [[ -z "$ref_path" ]] && continue
    if [[ ! -e "$skill_dir/$ref_path" ]]; then
      errors+=("[$skill_name] Referenced file not found: $ref_path")
    fi
  done < <(grep -oE '`(references|scripts|assets)/[^`]+`' "$skill_file" | sed 's/^`//; s/`$//' | sort -u)
done < <(find "$skills_root" -mindepth 1 -maxdepth 1 -type d -print0 | sort -z)

if [[ ${#errors[@]} -gt 0 ]]; then
  printf '%s\n' "${errors[@]}" >&2
  exit 1
fi

echo "Validation passed."
