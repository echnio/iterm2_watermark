#!/bin/sh

set -eu

config_dir=${ITERM2_PROJECT_BADGE_HOME:-"$HOME/.config/iterm2-project-badge"}
zshrc="$HOME/.zshrc"
begin_marker='# >>> iterm2-project-badge >>>'
end_marker='# <<< iterm2-project-badge <<<'

if [ -f "$zshrc" ]; then
  temp_file=$(mktemp)
  awk -v begin="$begin_marker" -v end="$end_marker" '
    $0 == begin { skipping = 1; next }
    $0 == end { skipping = 0; next }
    !skipping { print }
  ' "$zshrc" > "$temp_file"
  mv "$temp_file" "$zshrc"
fi

rm -f "$config_dir/iterm2-project-badge.zsh"
rmdir "$config_dir" 2>/dev/null || true

if [ "${TERM_PROGRAM-}" = "iTerm.app" ]; then
  printf '\033]1337;SetBadgeFormat=\007'
fi

printf 'Removed iTerm2 Project Badge.\n'
