# iTerm2 project badge integration for zsh.

iterm2_project_badge() {
  emulate -L zsh

  [[ ${TERM_PROGRAM-} == iTerm.app ]] || return 0

  local project branch label payload
  project=${PWD:t}
  label=$project

  branch=$(git symbolic-ref --quiet --short HEAD 2>/dev/null) \
    || branch=$(git rev-parse --short HEAD 2>/dev/null) \
    || branch=''

  [[ -n $branch ]] && label+="【$branch】"
  payload=$(print -rn -- "$label" | base64 | tr -d '\n')
  print -rn -- $'\e]1337;SetBadgeFormat='"$payload"$'\a'
}

iterm2_project_badge_watcher() {
  emulate -L zsh

  local directory=$1
  local interval=${ITERM2_PROJECT_BADGE_INTERVAL:-2}

  while [[ -d $directory ]]; do
    builtin cd -- "$directory" 2>/dev/null || return 0
    iterm2_project_badge
    sleep "$interval"
  done
}

iterm2_project_badge_stop_watcher() {
  [[ -n ${_iterm2_project_badge_watcher_pid-} ]] || return 0

  kill "$_iterm2_project_badge_watcher_pid" 2>/dev/null || true
  unset _iterm2_project_badge_watcher_pid
}

iterm2_project_badge_refresh() {
  iterm2_project_badge
  iterm2_project_badge_stop_watcher

  [[ ${TERM_PROGRAM-} == iTerm.app ]] || return 0
  (iterm2_project_badge_watcher "$PWD") > /dev/tty 2>/dev/null &!
  typeset -g _iterm2_project_badge_watcher_pid=$!
}

if [[ -z ${_iterm2_project_badge_hook_registered-} ]]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd iterm2_project_badge_refresh
  add-zsh-hook zshexit iterm2_project_badge_stop_watcher
  typeset -g _iterm2_project_badge_hook_registered=1
fi
