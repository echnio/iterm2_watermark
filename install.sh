#!/bin/sh

set -eu

script_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
config_dir=${ITERM2_PROJECT_BADGE_HOME:-"$HOME/.config/iterm2-project-badge"}
zshrc="$HOME/.zshrc"
begin_marker='# >>> iterm2-project-badge >>>'
end_marker='# <<< iterm2-project-badge <<<'

remove_managed_block() {
  input=$1
  temp_file=$(mktemp)
  awk -v begin="$begin_marker" -v end="$end_marker" '
    $0 == begin { skipping = 1; next }
    $0 == end { skipping = 0; next }
    !skipping { print }
  ' "$input" > "$temp_file"
  mv "$temp_file" "$input"
}

mkdir -p "$config_dir"
cp "$script_dir/iterm2-project-badge.zsh" "$config_dir/iterm2-project-badge.zsh"
touch "$zshrc"
remove_managed_block "$zshrc"

{
  printf '\n%s\n' "$begin_marker"
  printf 'source "%s"\n' "$config_dir/iterm2-project-badge.zsh"
  printf '%s\n' "$end_marker"
} >> "$zshrc"

printf 'Installed iTerm2 Project Badge. Open a new zsh session to apply it.\n'
