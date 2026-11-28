#!/bin/bash
set -euo pipefail
case "$JOB_RESULT" in
  queued) state=pending ;;
  success) state=success ;;
  failure) state=failure ;;
  cancelled) state=error ;;
  *) echo "Unexpected job result: $JOB_RESULT" >&2; exit 1 ;;
esac
gh api --method POST "repos/$GITHUB_REPOSITORY/statuses/$GITHUB_SHA" \
  -f state="$state" -f context='astar/render' \
  -f description="A-star render: $JOB_RESULT" \
  -f target_url="$GITHUB_SERVER_URL/$GITHUB_REPOSITORY/actions/runs/$GITHUB_RUN_ID" >/dev/null
