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

  [[ -n $branch ]] && label+=$'\ngit: '$branch
  payload=$(print -rn -- "$label" | base64 | tr -d '\n')
  print -rn -- $'\e]1337;SetBadgeFormat='"$payload"$'\a'
}

if [[ -z ${_iterm2_project_badge_hook_registered-} ]]; then
  autoload -Uz add-zsh-hook
  add-zsh-hook precmd iterm2_project_badge
  typeset -g _iterm2_project_badge_hook_registered=1
fi
