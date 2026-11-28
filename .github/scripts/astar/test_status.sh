#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
mock=$(mktemp -d)
trap 'rm -rf "$mock"' EXIT
cat > "$mock/gh" <<'SH'
#!/bin/bash
printf '%s\n' "$@" > "$STATUS_LOG"
SH
chmod +x "$mock/gh"
export PATH="$mock:$PATH" STATUS_LOG="$mock/args" GITHUB_REPOSITORY=Persie0/Playground GITHUB_SHA=abc GITHUB_SERVER_URL=https://github.com GITHUB_RUN_ID=123
for pair in queued:pending success:success failure:failure cancelled:error; do
  input=${pair%:*}; expected=${pair#*:}
  JOB_RESULT="$input" bash ./status-state.sh
  grep -Fx "state=$expected" "$STATUS_LOG" >/dev/null
  grep -Fx 'repos/Persie0/Playground/statuses/abc' "$STATUS_LOG" >/dev/null
  grep -Fx 'context=astar/render' "$STATUS_LOG" >/dev/null
  grep -Fx 'target_url=https://github.com/Persie0/Playground/actions/runs/123' "$STATUS_LOG" >/dev/null
done
rm "$STATUS_LOG"
if JOB_RESULT=unknown bash ./status-state.sh >/dev/null 2>&1; then echo 'unknown input accepted'; exit 1; fi
[[ ! -e "$STATUS_LOG" ]]
printf '4 state mappings and invalid-input case passed\n'
