#!/bin/sh
# Commits the encrypted state to main through the GitHub API, so that the
# commit is signed by GitHub and made by the org-infra App, the only actor
# allowed to bypass the main ruleset.
set -eu

file=state/terraform.tfstate
[ -f "$file" ] || { echo "No state to commit."; exit 0; }

api="repos/$GITHUB_REPOSITORY/contents/$file"
sha=$(gh api "$api?ref=main" --jq .sha 2>/dev/null || true)
if [ -n "$sha" ] && [ "$sha" = "$(git hash-object "$file")" ]; then
  echo "State unchanged."
  exit 0
fi

body=$(mktemp)
base64 -w0 "$file" | jq -Rs \
  --arg message "chore(state): apply ${GITHUB_SHA%"${GITHUB_SHA#???????}"}" \
  --arg sha "$sha" \
  '{message: $message, content: ., branch: "main"} + (if $sha == "" then {} else {sha: $sha} end)' \
  > "$body"
gh api -X PUT "$api" --input "$body" --jq .commit.html_url
