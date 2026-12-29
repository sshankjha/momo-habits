#!/usr/bin/env bash
# Tests post-review.sh with a fake gh command, so nothing is posted.
set -uo pipefail

script="$(cd "$(dirname "$0")" && pwd)/post-review.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
failed=0

mkdir "$work/bin"
cat >"$work/bin/gh" <<'GH'
#!/usr/bin/env bash
case "$*" in
  "api --paginate "*) echo "$EXISTING_COMMENT" ;;
  "api --method PATCH "*) echo updated >>"$CALLS" ;;
  "pr comment "*) echo created >>"$CALLS" ;;
  *) echo "unexpected: gh $*" >>"$CALLS"; exit 1 ;;
esac
GH
chmod +x "$work/bin/gh"

# check NAME RESULT EXISTING_COMMENT EXPECTED_EXIT EXPECTED_CALL [EXPECTED_TEXT]
check() {
  local name=$1 result=$2 existing=$3 want_exit=$4 want_call=$5 want_text=${6:-}
  : >"$work/calls"
  : >"$work/summary"
  PATH="$work/bin:$PATH" CALLS="$work/calls" EXISTING_COMMENT="$existing" RESULT="$result" \
    PR=1 AGENT=engineering TITLE=Engineering GITHUB_REPOSITORY=owner/repo \
    GITHUB_STEP_SUMMARY="$work/summary" bash "$script" >"$work/out" 2>&1
  local got_exit=$? got_call
  got_call=$(cat "$work/calls")
  if [[ $got_exit == "$want_exit" && $got_call == "$want_call" ]] && grep -qF -- "$want_text" "$work/summary" "$work/out"; then
    echo "ok: $name"
  else
    echo "FAILED: $name (exit $got_exit, wanted $want_exit; call '$got_call', wanted '$want_call'; text '$want_text')"
    failed=1
  fi
}

none='{"summary":"Fine.","findings":[]}'
suggestion='{"summary":"Fine.","findings":[{"blocking":false,"file":"A.swift","problem":"Long name."}]}'
blocker='{"summary":"Bug.","findings":[{"blocking":true,"file":"A.swift","line":3,"problem":"Crash.","fix":"Check first."}]}'
mixed='{"summary":"Bug.","findings":[{"blocking":false,"file":"A.swift","problem":"Long name."},{"blocking":true,"file":"B.swift","problem":"Crash."}]}'

check "no findings, no comment" "$none" "" 0 ""
check "no findings, earlier comment is updated" "$none" 42 0 updated "✅ Engineering"
check "suggestion only passes with a comment" "$suggestion" "" 0 created "**Suggestions**"
check "blocking finding fails" "$blocker" "" 1 created '`A.swift:3`: Crash. **Fix:** Check first.'
check "blocking finding updates the earlier comment" "$blocker" 42 1 updated "❌ Engineering"
check "one blocker among suggestions fails" "$mixed" "" 1 created "found 1 blocking"
check "missing result fails" "" "" 1 "" "didn't finish"
check "invalid JSON fails" "not json" "" 1 "" "didn't finish"
check "missing findings fails" '{"summary":"Fine."}' "" 1 "" "didn't finish"
check "finding without a blocking value fails" '{"summary":"s","findings":[{"file":"A.swift","problem":"p"}]}' "" 1 "" "didn't finish"

exit "$failed"
