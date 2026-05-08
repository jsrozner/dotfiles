#!/usr/local/bin/bash

# number of days to keep in trash-cli trash before suggesting deletion
_tempty_days=45

_wrap_trash_cli() {
  # \source avoids the source_with_echo that we aliased
  \source "$HOME/.dotfiles/tools/util/load_conda_env.sh"
  _load_conda_env _dotfiles_safe_rm
  env python3 "$HOME/.dotfiles/tools/safe_rm/safe_rm.py" "$@"
  _unload_conda_env
}
_rm_wrapper () {
  echo "Do you really want to use rm? If yes, use rrm. Otherwise use t as an alias for trash (brew info trash)"
  # indicate that rm did not succeed (maybe not needed for anything)
  return 1
}
rrm () {
  _wrap_cmd_with_time_expiry "rm" "Confirm you want to use real rm for 2 min? (Maybe you want trash!)" "120" "$@"
}
alias rm=_rm_wrapper
compdef rrm=rm  # get same zsh completion

tr () {
  _wrap_trash_cli "$@"
}
compdef t=rm
#compdef _wrap_trash_cli=rm
#alias t=_wrap_trash_cli

# support to easily empty the trash with some protections
_tempty_local() {
  trash-empty $_tempty_days "$@"
}
t-empty() {
  echo "Would delete (older than ${_tempty_days} days}:"
  yes | _tempty_local --dry-run
  echo "Proceed? (yes/no)"
  read response
  if [[ $response =~ ^[Yy](es)?$ ]]; then
    yes | _tempty_local --verbose
  else
    echo "Aborting"
  fi
}

# periodically check
[ $(yes | _tempty_local --dry-run | wc -l) -gt 0 ] &&
  _msg $0:$LINENO "It's time to empty the trash; Stuff around for more than ${_tempty_days} days. Run t-empty"

