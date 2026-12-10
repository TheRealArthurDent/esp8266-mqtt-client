#!/usr/bin/env bash
# Keeps the repository's GitHub settings in files (#169):
#
#   .github/rulesets/<name>.json   one file per ruleset, in the format GitHub
#                                  uses to export and import rulesets
#   .github/repo-settings.json     other settings (auto merge, branch cleanup,
#                                  secret scanning, ...), in the format of
#                                  `PATCH /repos/{owner}/{repo}`
#   .github/actions-settings.json  the GITHUB_TOKEN defaults, in the format of
#                                  `PUT .../actions/permissions/workflow`
#   .github/pages.json             the GitHub Pages source, in the format of
#                                  `POST|PUT .../pages`
<<<<<<< HEAD
=======
#   .github/actions-variables.json Actions variables (`vars.<NAME>`), as
#                                  {"NAME": "value"}; only for values that
#                                  aren't secret, secrets stay in the UI
#   .github/actions-secrets.json   names of the Actions secrets the workflows
#                                  need, as ["NAME", ...]; diff and apply only
#                                  check that they are set, values never leave
#                                  the UI
>>>>>>> upstream/main
#
#   scripts/github-settings.sh export [--force]  # write the live settings to the files
#   scripts/github-settings.sh diff              # show how the files differ from GitHub
#   scripts/github-settings.sh apply             # send the files to GitHub
#
# The repository is the one the `origin` remote points to, so the script works
# unchanged in every repo downstream of esp8266-wifi-participant; REPO=owner/name
# overrides it. Every file is optional; settings not in a file are left alone.
# A ruleset file matches a ruleset by its "name". export skips files that
# already exist unless --force is given, so it never overwrites local edits; for
# the JSON settings files it exports the fields the file already lists. apply
# leaves rulesets without a file alone; delete those in the UI.
#
# Needs gh, logged in as a repository admin, and jq. Tests:
# scripts/github-settings-test.sh.
set -euo pipefail

ROOT="$(git rev-parse --show-toplevel)"
RULESETS_DIR="$ROOT/.github/rulesets"
SETTINGS_FILE="$ROOT/.github/repo-settings.json"
ACTIONS_FILE="$ROOT/.github/actions-settings.json"
PAGES_FILE="$ROOT/.github/pages.json"
<<<<<<< HEAD
=======
VARIABLES_FILE="$ROOT/.github/actions-variables.json"
SECRETS_FILE="$ROOT/.github/actions-secrets.json"
>>>>>>> upstream/main

origin_repo() {
  git -C "$ROOT" remote get-url origin |
    sed -E 's#^(https://|ssh://)?([^@/]*@)?github\.com[:/]##; s#\.git$##; s#/$##'
}
REPO="${REPO:-$(origin_repo)}"

# The fields GitHub accepts when creating or updating a ruleset.
FIELDS='{name, target, enforcement, conditions, rules, bypass_actors}'

# --- rulesets ---------------------------------------------------------------

live_ids() {
  gh api "repos/$REPO/rulesets?includes_parents=false" --paginate --jq '.[].id'
}

live_ruleset() {
  gh api "repos/$REPO/rulesets/$1" | jq --sort-keys "$FIELDS"
}

id_by_name() {
  gh api "repos/$REPO/rulesets?includes_parents=false" --paginate \
    --jq ".[] | select(.name == \"$1\") | .id"
}

ruleset_files() {
  compgen -G "$RULESETS_DIR/*.json" || true
}

rulesets_export() {
  local force="${1:-}"
  mkdir -p "$RULESETS_DIR"
  for id in $(live_ids); do
    local json name file
    json="$(live_ruleset "$id")"
    name="$(jq -r .name <<<"$json")"
    file="$RULESETS_DIR/$name.json"
    if [[ -e "$file" && "$force" != "--force" ]]; then
      echo "skip   ruleset $name (file exists, use --force to overwrite)"
      continue
    fi
    jq . <<<"$json" >"$file"
    echo "export ruleset $name -> ${file#"$ROOT/"}"
  done
}

rulesets_diff() {
  local changed=0 file name id
  for file in $(ruleset_files); do
    name="$(jq -r .name "$file")"
    id="$(id_by_name "$name")"
    if [[ -z "$id" ]]; then
      echo "new    ruleset $name (not on GitHub yet)"
      changed=1
      continue
    fi
    if ! diff -u --label "github/ruleset/$name" --label "file/ruleset/$name" \
      <(live_ruleset "$id") <(jq --sort-keys "$FIELDS" "$file"); then
      changed=1
    fi
  done
  return "$changed"
}

rulesets_apply() {
  local file name id
  for file in $(ruleset_files); do
    name="$(jq -r .name "$file")"
    id="$(id_by_name "$name")"
    if [[ -z "$id" ]]; then
      jq "$FIELDS" "$file" | gh api --method POST "repos/$REPO/rulesets" --input - >/dev/null
      echo "create ruleset $name"
    else
      jq "$FIELDS" "$file" | gh api --method PUT "repos/$REPO/rulesets/$id" --input - >/dev/null
      echo "update ruleset $name"
    fi
  done
}

# --- JSON settings files ----------------------------------------------------
# Each is a file, the endpoint it is read from, and how it is written.

# The live values of exactly the fields the file sets, nested ones included.
# $1: file, $2: live JSON. Prints {} when $2 is empty (not set up on GitHub).
pick_fields() {
  jq --sort-keys --slurpfile want "$1" '
    . as $live
    | [$want[0] | paths(scalars)] as $paths
    | reduce $paths[] as $p ({}; setpath($p; $live | getpath($p)))' <<<"${2:-null}"
}

live_json() {
  case "$1" in
    "$SETTINGS_FILE") gh api "repos/$REPO" ;;
    "$ACTIONS_FILE") gh api "repos/$REPO/actions/permissions/workflow" ;;
    # 404 while Pages is off.
    "$PAGES_FILE") gh api "repos/$REPO/pages" 2>/dev/null || true ;;
<<<<<<< HEAD
=======
    # As {"NAME": "value"}, like the file. Variables the file doesn't list
    # are left out by pick_fields.
    "$VARIABLES_FILE")
      gh api "repos/$REPO/actions/variables?per_page=30" --paginate \
        --jq '.variables | map({(.name): .value}) | add // {}' | jq -s 'add // {}'
      ;;
>>>>>>> upstream/main
  esac
}

json_export() {
  local file="$1" force="${2:-}"
  [[ -e "$file" ]] || return 0
  if [[ "$force" != "--force" ]]; then
    echo "skip   ${file#"$ROOT/"} (file exists, use --force to overwrite)"
    return
  fi
  local live
  live="$(pick_fields "$file" "$(live_json "$file")")"
  jq . <<<"$live" >"$file"
  echo "export ${file#"$ROOT/"}"
}

json_diff() {
  local file="$1" name
  [[ -e "$file" ]] || return 0
  name="$(basename "$file" .json)"
  diff -u --label "github/$name" --label "file/$name" \
    <(pick_fields "$file" "$(live_json "$file")") <(jq --sort-keys . "$file")
}

json_apply() {
  local file="$1"
  [[ -e "$file" ]] || return 0
  case "$file" in
    "$SETTINGS_FILE") gh api --method PATCH "repos/$REPO" --input "$file" >/dev/null ;;
    "$ACTIONS_FILE") gh api --method PUT "repos/$REPO/actions/permissions/workflow" --input "$file" >/dev/null ;;
    "$PAGES_FILE")
      if [[ -n "$(live_json "$file")" ]]; then
        gh api --method PUT "repos/$REPO/pages" --input "$file" >/dev/null
      else
        gh api --method POST "repos/$REPO/pages" --input "$file" >/dev/null
      fi
      ;;
<<<<<<< HEAD
=======
    "$VARIABLES_FILE")
      local live name
      live="$(live_json "$file")"
      for name in $(jq -r 'keys[]' "$file"); do
        if jq -e --arg n "$name" 'has($n)' <<<"$live" >/dev/null; then
          jq --arg n "$name" '{name: $n, value: .[$n]}' "$file" |
            gh api --method PATCH "repos/$REPO/actions/variables/$name" --input - >/dev/null
        else
          jq --arg n "$name" '{name: $n, value: .[$n]}' "$file" |
            gh api --method POST "repos/$REPO/actions/variables" --input - >/dev/null
        fi
      done
      ;;
>>>>>>> upstream/main
  esac
  echo "update ${file#"$ROOT/"}"
}

<<<<<<< HEAD
JSON_FILES=("$SETTINGS_FILE" "$ACTIONS_FILE" "$PAGES_FILE")
=======
JSON_FILES=("$SETTINGS_FILE" "$ACTIONS_FILE" "$PAGES_FILE" "$VARIABLES_FILE")

# --- Actions secrets (checked, never written) ------------------------------

secrets_check() {
  [[ -e "$SECRETS_FILE" ]] || return 0
  local live missing=0 name
  live="$(gh api "repos/$REPO/actions/secrets?per_page=30" --paginate --jq '.secrets[].name')"
  for name in $(jq -r '.[]' "$SECRETS_FILE"); do
    if ! grep -qxF "$name" <<<"$live"; then
      echo "missing secret $name (set it in Settings > Secrets and variables > Actions)"
      missing=1
    fi
  done
  return "$missing"
}
>>>>>>> upstream/main

# --- commands ---------------------------------------------------------------

cmd_diff() {
  local changed=0 file
  rulesets_diff || changed=1
  for file in "${JSON_FILES[@]}"; do
    json_diff "$file" || changed=1
  done
<<<<<<< HEAD
=======
  secrets_check || changed=1
>>>>>>> upstream/main
  [[ "$changed" == 0 ]] && echo "GitHub ($REPO) matches the files"
  return "$changed"
}

case "${1:-}" in
  export)
    rulesets_export "${2:-}"
    for file in "${JSON_FILES[@]}"; do json_export "$file" "${2:-}"; done
    ;;
  diff) cmd_diff ;;
  apply)
    echo "applying to $REPO"
    rulesets_apply
    for file in "${JSON_FILES[@]}"; do json_apply "$file"; done
<<<<<<< HEAD
=======
    secrets_check
>>>>>>> upstream/main
    ;;
  *)
    echo "usage: $0 export [--force] | diff | apply" >&2
    exit 2
    ;;
esac
