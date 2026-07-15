#!/usr/bin/env bash
# Records Claude Code agent state per tmux pane so the tmux status bar
# can surface which panes have an agent working or waiting for input.
#
# Invoked from Claude Code hooks (UserPromptSubmit / PreToolUse / Stop /
# SessionEnd). State files live at
# ~/.cache/claude-tmux-agent-status/<pane-id>.state. If Claude isn't
# running inside tmux, this script is a no-op.

set -uo pipefail

event="${1:-}"
[ -z "$event" ] && exit 0
[ -z "${TMUX_PANE:-}" ] && exit 0

dir="$HOME/.cache/claude-tmux-agent-status"
mkdir -p "$dir"

state_file="$dir/${TMUX_PANE#%}.state"

# Walk up the process tree from this hook to find the claude PID. Stored
# alongside the state so the status script can drop the file when claude
# exits without firing SessionEnd (e.g. force-killed or crashed).
find_claude_pid() {
  local pid=$PPID
  while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
    local comm
    comm=$(ps -o comm= -p "$pid" 2>/dev/null | tr -d ' ')
    if [ "$comm" = "claude" ]; then
      printf '%s\n' "$pid"
      return
    fi
    pid=$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')
  done
}

write_state() {
  local state=$1
  local cpid
  cpid=$(find_claude_pid)
  if [ -n "$cpid" ]; then
    printf '%s %s\n' "$state" "$cpid" >"$state_file"
  else
    printf '%s\n' "$state" >"$state_file"
  fi
}

# Only flag "waiting" if the user isn't already looking at this pane. A pane
# is "viewed" when it's the active pane of an active window in a session
# that has at least one attached client.
mark_waiting_unless_viewed() {
  local viewed
  viewed=$(tmux list-panes -a -F '#{pane_id} #{pane_active} #{window_active} #{session_attached}' 2>/dev/null \
    | awk -v p="$TMUX_PANE" '$1==p && $2==1 && $3==1 && $4>=1 {print 1; exit}')
  if [ -n "$viewed" ]; then
    rm -f "$state_file"
  else
    write_state waiting
  fi
}

case "$event" in
  UserPromptSubmit)
    write_state working
    ;;
  PreToolUse)
    # AskUserQuestion and ExitPlanMode block for a user response between
    # PreToolUse and PostToolUse with no intermediate event, so treat them
    # as waiting.
    tool_name=$(jq -r '.tool_name // empty' 2>/dev/null) || tool_name=""
    case "$tool_name" in
      AskUserQuestion|ExitPlanMode)
        mark_waiting_unless_viewed
        ;;
      *)
        write_state working
        ;;
    esac
    ;;
  Stop)
    mark_waiting_unless_viewed
    ;;
  SessionEnd)
    rm -f "$state_file"
    ;;
esac

exit 0
