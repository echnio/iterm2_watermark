#!/bin/sh

set -eu

repo_dir=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT
test_home="$tmp_dir/home"
config_home="$tmp_dir/config"
zshrc="$test_home/.zshrc"

fail() {
  printf '%s\n' "not ok - $1" >&2
  exit 1
}

marker_count() {
  grep -c '^# >>> iterm2-project-badge >>>$' "$zshrc" 2>/dev/null || true
}

mkdir -p "$test_home"
printf '%s\n' '# user setting' > "$zshrc"

HOME="$test_home" ITERM2_PROJECT_BADGE_HOME="$config_home" sh "$repo_dir/install.sh"

[ -f "$config_home/iterm2-project-badge.zsh" ] || fail 'installer copies the badge script'
[ "$(marker_count)" = 1 ] || fail 'installer writes one marked zshrc block'
grep -q '^# user setting$' "$zshrc" || fail 'installer preserves existing zshrc content'
printf '%s\n' 'ok - installer copies script and preserves zshrc'

HOME="$test_home" ITERM2_PROJECT_BADGE_HOME="$config_home" sh "$repo_dir/install.sh"
[ "$(marker_count)" = 1 ] || fail 'installer is idempotent'
printf '%s\n' 'ok - installer is idempotent'

uninstall_output=$(TERM_PROGRAM=iTerm.app HOME="$test_home" ITERM2_PROJECT_BADGE_HOME="$config_home" sh "$repo_dir/uninstall.sh")
[ ! -e "$config_home/iterm2-project-badge.zsh" ] || fail 'uninstaller removes installed script'
[ "$(marker_count)" = 0 ] || fail 'uninstaller removes only its marked block'
grep -q '^# user setting$' "$zshrc" || fail 'uninstaller preserves existing zshrc content'
expected_clear=$(printf '\033]1337;SetBadgeFormat=\007')
printf '%s' "$uninstall_output" | grep -F "$expected_clear" >/dev/null || fail 'uninstaller clears the current iTerm badge'
printf '%s\n' 'ok - uninstaller removes only managed files'
