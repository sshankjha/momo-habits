#!/usr/bin/env bash
# Turns one reviewer's result into a passing or failing check. Comments on the pull
# request only when there are findings. If an earlier comment has been dealt with,
# that comment is updated to say so. Fails if the review is missing or has a
# blocking finding.
set -euo pipefail

if ! jq -e '(.summary | type == "string") and (.findings | type == "array") and all(.findings[]; .blocking | type == "boolean")' <<<"$RESULT" >/dev/null 2>&1; then
  echo "::error::The $TITLE review didn't finish, so this check can't pass. Run it again."
  exit 1
fi

blocking=$(jq '[.findings[] | select(.blocking)] | length' <<<"$RESULT")
total=$(jq '.findings | length' <<<"$RESULT")
marker="<!-- review:$AGENT -->"
comment=$(mktemp)

jq -r --arg marker "$marker" --arg title "$TITLE" --argjson blocking "$blocking" '
  def item: "- `\(.file)\(if .line then ":\(.line)" else "" end)`: \(.problem)\(if .fix then " **Fix:** \(.fix)" else "" end)";
  def section($name; $items): if ($items | length) > 0 then ["", "**\($name)**", ""] + ($items | map(item)) else [] end;
  [$marker, "### \(if $blocking == 0 then "✅" else "❌" end) \($title)", "", .summary]
  + section("Must fix before merging"; [.findings[] | select(.blocking)])
  + section("Suggestions"; [.findings[] | select(.blocking | not)])
  | join("\n")
' <<<"$RESULT" >"$comment"

cat "$comment" >>"$GITHUB_STEP_SUMMARY"

existing=$(gh api --paginate "repos/$GITHUB_REPOSITORY/issues/$PR/comments" \
  --jq ".[] | select(.user.login == \"github-actions[bot]\" and (.body | startswith(\"$marker\"))) | .id" | sed -n 1p)

if [[ -n "$existing" ]]; then
  gh api --method PATCH "repos/$GITHUB_REPOSITORY/issues/comments/$existing" --field body=@"$comment" >/dev/null
elif ((total > 0)); then
  gh pr comment "$PR" --repo "$GITHUB_REPOSITORY" --body-file "$comment"
fi

if ((blocking > 0)); then
  echo "::error::$TITLE found $blocking blocking issue(s). See the pull request comment."
  exit 1
fi
