#!/usr/bin/env bash
# Tests for scripts/github-settings.sh. A fake `gh` on PATH plays GitHub: it
# answers GET requests from fixture files and logs every call, so the tests
# check which API calls `diff` and `apply` make without touching GitHub.
#
#   bash scripts/github-settings-test.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCRIPT="$ROOT/scripts/github-settings.sh"
fails=0

# Sets up a throwaway repo with the given settings files and a fake gh.
# $1: "pages" to let GET .../pages answer as if Pages were enabled.
setup() {
  WORK="$(mktemp -d)"
  mkdir -p "$WORK/repo/.github/rulesets" "$WORK/bin" "$WORK/api"
  git -C "$WORK/repo" init -q
  git -C "$WORK/repo" remote add origin "git@github.com:Owner/some-repo.git"
  cp "$ROOT/.github/rulesets/"*.json "$WORK/repo/.github/rulesets/"
  cp "$ROOT/.github/repo-settings.json" "$ROOT/.github/actions-settings.json" \
    "$ROOT/.github/pages.json" "$WORK/repo/.github/"

<<<<<<< HEAD
=======
  # Actions variables: one already on GitHub, one missing.
  echo '{"PR_CREATOR_CLIENT_ID": "Iv1.new", "OTHER": "x"}' >"$WORK/repo/.github/actions-variables.json"
  echo '{"variables": [{"name": "PR_CREATOR_CLIENT_ID", "value": "Iv1.old"}, {"name": "UNMANAGED", "value": "y"}]}' \
    >"$WORK/api/actions_variables"

  # Actions secrets: names only; one set, one missing.
  echo '["PR_CREATOR_PRIVATE_KEY", "MISSING_KEY"]' >"$WORK/repo/.github/actions-secrets.json"
  echo '{"secrets": [{"name": "PR_CREATOR_PRIVATE_KEY"}, {"name": "UNLISTED"}]}' >"$WORK/api/actions_secrets"

>>>>>>> upstream/main
  # Live state: one ruleset that matches a file by name, the rest missing.
  echo '[{"id": 7, "name": "block-force-push"}]' >"$WORK/api/rulesets"
  cp "$WORK/repo/.github/rulesets/block-force-push.json" "$WORK/api/rulesets_7"
  echo '{"allow_auto_merge": false, "delete_branch_on_merge": true}' >"$WORK/api/repo"
  echo '{"default_workflow_permissions": "read", "can_approve_pull_request_reviews": false}' \
    >"$WORK/api/workflow"
  if [[ "${1:-}" == "pages" ]]; then
    echo '{"build_type": "legacy", "source": {"branch": "gh-pages", "path": "/"}}' >"$WORK/api/pages"
  fi

  cat >"$WORK/bin/gh" <<'EOF'
#!/usr/bin/env bash
# Fake gh: logs "METHOD PATH" and answers GETs from $API/<path with / -> _>.
method=GET path="" jq=""
while (($#)); do
  case "$1" in
    api) ;;
    --method) method="$2"; shift ;;
    --jq) jq="$2"; shift ;;
    --input) [[ "$2" == - ]] && cat >/dev/null; shift ;;
    --paginate) ;;
    *) path="$1" ;;
  esac
  shift
done
echo "$method ${path%%\?*}" >>"$API/log"
[[ "$method" == GET ]] || exit 0
key="$(sed -E 's#\?.*##; s#^repos/[^/]+/[^/]+/?##; s#/#_#g' <<<"$path")"
[[ -z "$key" ]] && key=repo
[[ "$key" == actions_permissions_workflow ]] && key=workflow
if [[ ! -e "$API/$key" ]]; then echo "gh: Not Found (HTTP 404)" >&2; exit 1; fi
if [[ -n "$jq" ]]; then jq -r "$jq" "$API/$key"; else cat "$API/$key"; fi
EOF
  chmod +x "$WORK/bin/gh"
  export API="$WORK/api" PATH="$WORK/bin:$PATH"
}

teardown() { rm -rf "$WORK"; }

run() { (cd "$WORK/repo" && bash "$SCRIPT" "$@"); }

check() {
  local desc="$1"; shift
  if "$@"; then
    echo "ok   $desc"
  else
    echo "FAIL $desc"
    fails=$((fails + 1))
  fi
}

logged() { grep -qxF "$1" "$API/log"; }
not_logged() { ! grep -qxF "$1" "$API/log"; }

# --- apply ------------------------------------------------------------------

setup
run apply >/dev/null 2>&1 || true
check "apply updates a ruleset that exists by name" logged "PUT repos/Owner/some-repo/rulesets/7"
check "apply creates the rulesets that don't exist" logged "POST repos/Owner/some-repo/rulesets"
check "apply patches the repository settings" logged "PATCH repos/Owner/some-repo"
check "apply sets the Actions workflow permissions" \
  logged "PUT repos/Owner/some-repo/actions/permissions/workflow"
<<<<<<< HEAD
=======
check "apply updates an Actions variable that exists" \
  logged "PATCH repos/Owner/some-repo/actions/variables/PR_CREATOR_CLIENT_ID"
check "apply creates an Actions variable that is missing" \
  logged "POST repos/Owner/some-repo/actions/variables"
check "apply leaves variables without an entry alone" \
  not_logged "PATCH repos/Owner/some-repo/actions/variables/UNMANAGED"
>>>>>>> upstream/main
check "apply enables Pages when it is off" logged "POST repos/Owner/some-repo/pages"
check "apply targets the repo of the origin remote" not_logged "PATCH repos/TheRealArthurDent/esp8266-wifi-participant"
teardown

setup pages
run apply >/dev/null 2>&1 || true
check "apply updates Pages when it is on" logged "PUT repos/Owner/some-repo/pages"
check "apply doesn't create Pages twice" not_logged "POST repos/Owner/some-repo/pages"
teardown

setup
REPO=Other/name run apply >/dev/null 2>&1 || true
check "REPO overrides the origin remote" logged "PATCH repos/Other/name"
teardown

# --- diff -------------------------------------------------------------------

setup pages
out="$(run diff 2>&1 || true)"
check "diff reports missing rulesets" grep -q "new    ruleset require-review" <<<"$out"
check "diff shows changed repo settings" grep -q '^-  "allow_auto_merge": false' <<<"$out"
check "diff shows changed Actions settings" grep -q '^-  "can_approve_pull_request_reviews": false' <<<"$out"
<<<<<<< HEAD
=======
check "diff shows changed Actions variables" grep -q '^-  "PR_CREATOR_CLIENT_ID": "Iv1.old"' <<<"$out"
check "diff shows missing Actions variables" grep -q '^+  "OTHER": "x"' <<<"$out"
check "diff ignores variables without an entry" bash -c "! grep -q UNMANAGED <<<'$out'"
check "diff names a missing secret" grep -q "missing secret MISSING_KEY" <<<"$out"
check "diff doesn't flag a secret that is set" bash -c "! grep -q 'missing secret PR_CREATOR_PRIVATE_KEY' <<<'$out'"
>>>>>>> upstream/main
check "diff changes nothing on GitHub" not_logged "PATCH repos/Owner/some-repo"
teardown

setup pages
# Make GitHub match the files.
echo '[{"id": 7, "name": "block-force-push"}]' >"$API/rulesets"
rm "$WORK"/repo/.github/rulesets/require-*.json
cp "$ROOT/.github/repo-settings.json" "$API/repo"
cp "$ROOT/.github/actions-settings.json" "$API/workflow"
cp "$ROOT/.github/pages.json" "$API/pages"
<<<<<<< HEAD
check "diff is quiet and succeeds when GitHub matches" run diff
teardown

=======
echo '{"variables": [{"name": "PR_CREATOR_CLIENT_ID", "value": "Iv1.new"}, {"name": "OTHER", "value": "x"}]}' \
  >"$API/actions_variables"
echo '{"secrets": [{"name": "PR_CREATOR_PRIVATE_KEY"}, {"name": "MISSING_KEY"}]}' >"$API/actions_secrets"
check "diff is quiet and succeeds when GitHub matches" run diff
teardown

setup pages
out="$(run apply 2>&1 || true)"
check "apply names a missing secret" grep -q "missing secret MISSING_KEY" <<<"$out"
check "apply never writes a secret" not_logged "PUT repos/Owner/some-repo/actions/secrets/MISSING_KEY"
teardown

>>>>>>> upstream/main
setup
check "diff fails when Pages is off" bash -c "! (cd '$WORK/repo' && bash '$SCRIPT' diff >/dev/null 2>&1)"
teardown

# --- export -----------------------------------------------------------------

setup pages
out="$(run export 2>&1 || true)"
check "export never overwrites files without --force" grep -q "skip   ruleset block-force-push" <<<"$out"
run export --force >/dev/null 2>&1 || true
check "export --force writes the live Actions settings" \
  grep -q '"can_approve_pull_request_reviews": false' "$WORK/repo/.github/actions-settings.json"
<<<<<<< HEAD
=======
check "export --force writes the live variables it lists" \
  grep -q '"PR_CREATOR_CLIENT_ID": "Iv1.old"' "$WORK/repo/.github/actions-variables.json"
>>>>>>> upstream/main
teardown

echo
if ((fails)); then
  echo "$fails test(s) failed"
  exit 1
fi
echo "all tests passed"
