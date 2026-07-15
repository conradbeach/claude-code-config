# Loads the Conrad-specific shell functions (chp, chia, chma, chgcs, chsl,
# chdo, report_result, etc.) into Claude Code's Bash tool so it can invoke them by
# name. Wired up by `export BASH_ENV=...` in omarchy/bashrc, which bash reads
# on every non-interactive subshell startup. Lives in claude/ rather than
# alongside the functions because Claude Code is the only caller — interactive
# shells already source these via omarchy/bashrc directly.

# GCR ssh-agent — needed for git SSH signing in Claude Code's non-interactive
# subshells on Linux. macOS uses its own Keychain agent. Only set if the
# socket exists to avoid overwriting a working agent from the environment.
if [[ "$(uname)" == "Linux" ]]; then
  _gcr_sock="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/gcr/ssh"
  [[ -S "$_gcr_sock" ]] && export SSH_AUTH_SOCK="$_gcr_sock"
  unset _gcr_sock
fi

for f in "$HOME"/development/dotfiles/omarchy/functions/*.bash; do
  [ -r "$f" ] && . "$f"
done

if [ "$WORK_MACHINE" = "true" ]; then
  for f in "$HOME"/development/dotfiles/omarchy/functions/work/*.bash; do
    [ -r "$f" ] && . "$f"
  done
fi
