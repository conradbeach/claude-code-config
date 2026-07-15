#!/usr/bin/env bash
# PostToolBatch hook: stop Claude's agentic loop once the account's 5-hour
# usage reaches a threshold, leaving headroom for other Claude surfaces
# (Claude chat, etc.) before the hard limit kicks in.
#
# Claude Code never hands usage/rate-limit data to hooks — only the status
# line receives `rate_limits.five_hour.used_percentage`. So the status line
# stashes that number in a file each render, and this hook reads it back.
# The reading lags by at most one model call, which trips the guard slightly
# early rather than late — the safe direction.
#
# Threshold: CLAUDE_USAGE_STOP_THRESHOLD (percent). settings.json ships the
# value; this script falls back to 80 only if the var is unset. Raise it
# mid-session to push past a stop.
#
# Silent (exit 0, loop continues) when:
#   - this is a work machine (WORK_MACHINE=true) — limits are high enough not to guard
#   - the usage file doesn't exist yet (status line hasn't rendered)
#   - the file is empty or non-numeric
#   - usage is below the threshold
#
# Blocks (decision: block) when usage is at/above the threshold. Sending a
# new message resumes work — there is no guard on prompts — though the next
# tool batch will stop again until usage drops or the threshold is raised.
#
# Fail-open: any surprise (missing awk, garbled file) exits 0 rather than
# blocking. A broken hook that trapped every batch would be worse than a
# quiet one.

set -u

# Work machines run on a work account whose usage limits are much higher than
# the personal Pro plan — high enough that there's no need to guard against
# them — so skip the guard entirely. WORK_MACHINE is exported in ~/.bashrc on
# work machines (see omarchy/setup/helpers.sh).
[ "${WORK_MACHINE:-}" = "true" ] && exit 0

threshold="${CLAUDE_USAGE_STOP_THRESHOLD:-80}"
usage_file="$HOME/.claude/.five-hour-usage"

[ -r "$usage_file" ] || exit 0

usage=$(cat "$usage_file" 2>/dev/null) || exit 0
[ -n "$usage" ] || exit 0

# Numeric comparison (values can be fractional, e.g. 82.5). awk exits 0 when
# usage >= threshold; guard against a non-numeric file by requiring a match.
awk -v u="$usage" -v t="$threshold" \
  'BEGIN { exit !(u ~ /^[0-9]+(\.[0-9]+)?$/ && u + 0 >= t) }' || exit 0

cat <<EOF
{
  "decision": "block",
  "reason": "Paused at ${usage}% of your 5-hour usage limit (stop threshold ${threshold}%). Stopping to leave headroom for Claude chat. Send a new message to keep going, or raise CLAUDE_USAGE_STOP_THRESHOLD."
}
EOF
