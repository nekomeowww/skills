#!/usr/bin/env bash
set -euo pipefail

# Usage: fetch-pr-reviews.sh <owner/repo> [reviewer-login] [per-page]
REPO="${1:?usage: fetch-pr-reviews.sh <owner/repo> [reviewer-login] [per-page]}"
REVIEWER="${2:-}"
LIMIT="${3:-100}"

gh api "repos/${REPO}/pulls/comments?sort=created&direction=desc&per_page=${LIMIT}" \
  | jq --arg reviewer "$REVIEWER" '
    map({
      id,
      in_reply_to_id,
      pr: (.pull_request_url | split("/") | last),
      user: .user.login,
      path,
      line: (.line // .original_line),
      commit: .original_commit_id,
      created_at,
      body,
      diff_hunk
    })
    | group_by(.in_reply_to_id // .id)
    | map(sort_by(.created_at))
    | map(select(
        ($reviewer == "") or (.[0].user == $reviewer)
      ))
    | map({
        pr: .[0].pr,
        path: .[0].path,
        line: .[0].line,
        commit: .[0].commit,
        reviewer: .[0].user,
        comment: .[0].body,
        replies: (.[1:] | map({user, body})),
        diff_hunk: .[0].diff_hunk
      })
  '
