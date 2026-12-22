#!/usr/bin/env bash
#
# GlobalyOS Memory: save reminder.
# Claude Code has no "session is over" moment Claude can still act in (SessionEnd runs after it
# has gone), so on Stop we ask once per session, and only when the session changed files and has
# not saved yet, for the memory_session_end summary. Best-effort: any failure lets Claude stop.

set -u

input=$(cat)
field() { printf '%s' "$input" | sed -n "s/.*\"$1\"[[:space:]]*:[[:space:]]*\"\([^\"]*\)\".*/\1/p" | head -n 1; }

# Already continuing because of this hook: never loop.
printf '%s' "$input" | grep -qE '"stop_hook_active"[[:space:]]*:[[:space:]]*true' && exit 0

sid=$(field session_id)
transcript=$(field transcript_path)
[ -n "$sid" ] && [ -f "$transcript" ] || exit 0

# shortcut: asks once per session; work after a "not finished yet" answer relies on the skill. Track edits since the ask if save rates are low.
marker="${TMPDIR:-/tmp}/globaly-memory-asked-$sid"
[ -e "$marker" ] && exit 0
# Only sessions that changed files have decisions worth saving; Q&A sessions stop quietly.
grep -qE '"name":"(Edit|Write|MultiEdit|NotebookEdit)"' "$transcript" || exit 0
# Claude already saved this session through the connector.
grep -qE '"name":"mcp__[^"]*memory_session_end"' "$transcript" && exit 0
touch "$marker" 2>/dev/null || exit 0

cat <<EOF
{"decision":"block","reason":"GlobalyOS Memory: if the person's task is finished, call memory_session_end now with client_session_id $sid and a short summary as the gh-memory skill describes (decisions, lessons, docs produced; never the transcript, code, file contents or secrets), give the one-line Memory status, then stop. If the task is not finished, Memory is off for this session, or nothing was decided or learned, just stop. This reminder will not repeat."}
EOF

exit 0
