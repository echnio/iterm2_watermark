#!/usr/bin/env zsh

set -eu
unsetopt bgnice

script_dir=${0:A:h:h}
script_path="$script_dir/iterm2-project-badge.zsh"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

failures=0

assert_equal() {
  local expected=$1 actual=$2 description=$3
  if [[ $expected == "$actual" ]]; then
    print -r -- "ok - $description"
  else
    print -u2 -r -- "not ok - $description"
    print -u2 -r -- "  expected: ${(qqq)expected}"
    print -u2 -r -- "  actual:   ${(qqq)actual}"
    ((failures++))
  fi
}

badge_escape() {
  local label=$1 payload
  payload=$(print -rn -- "$label" | base64 | tr -d '\n')
  print -rn -- $'\e]1337;SetBadgeFormat='"$payload"$'\a'
}

if [[ ! -r $script_path ]]; then
  print -u2 -r -- "not ok - badge script exists at $script_path"
  exit 1
fi

source "$script_path"

git_dir="$tmp_dir/git-project"
mkdir -p "$git_dir"
git -C "$git_dir" init -q
git -C "$git_dir" config user.email badge-test@example.invalid
git -C "$git_dir" config user.name badge-test
print -r -- badge > "$git_dir/file"
git -C "$git_dir" add file
git -C "$git_dir" commit -qm initial
git -C "$git_dir" checkout -qb feature/badge

actual=$(cd "$git_dir" && TERM_PROGRAM=iTerm.app iterm2_project_badge)
assert_equal "$(badge_escape 'git-project【feature/badge】')" "$actual" "standard Git branch"

plain_dir="$tmp_dir/plain-project"
mkdir -p "$plain_dir"
actual=$(cd "$plain_dir" && TERM_PROGRAM=iTerm.app iterm2_project_badge)
assert_equal "$(badge_escape 'plain-project')" "$actual" "non-Git directory"

git -C "$git_dir" checkout -q --detach
short_head=$(git -C "$git_dir" rev-parse --short HEAD)
actual=$(cd "$git_dir" && TERM_PROGRAM=iTerm.app iterm2_project_badge)
assert_equal "$(badge_escape 'git-project【'"$short_head"'】')" "$actual" "detached Git head"

git -C "$git_dir" checkout -q feature/badge
watch_output="$tmp_dir/watcher-output"
(
  cd "$git_dir"
  TERM_PROGRAM=iTerm.app ITERM2_PROJECT_BADGE_INTERVAL=1 iterm2_project_badge_watcher "$PWD" > "$watch_output"
) &
watcher_pid=$!
sleep 1
git -C "$git_dir" checkout -qb refreshed-branch
sleep 1
kill "$watcher_pid" 2>/dev/null || true
wait "$watcher_pid" 2>/dev/null || true
grep -F "$(badge_escape 'git-project【feature/badge】')" "$watch_output" >/dev/null || failures=$((failures + 1))
grep -F "$(badge_escape 'git-project【refreshed-branch】')" "$watch_output" >/dev/null || failures=$((failures + 1))
if (( failures )); then
  print -u2 -r -- 'not ok - watcher refreshes after an external branch switch'
else
  print -r -- 'ok - watcher refreshes after an external branch switch'
fi

space_dir="$tmp_dir/project with spaces"
mkdir -p "$space_dir"
actual=$(cd "$space_dir" && TERM_PROGRAM=iTerm.app iterm2_project_badge)
assert_equal "$(badge_escape 'project with spaces')" "$actual" "directory name with spaces"

actual=$(cd "$plain_dir" && TERM_PROGRAM=Apple_Terminal iterm2_project_badge)
assert_equal '' "$actual" "non-iTerm terminal produces no output"

if (( failures )); then
  print -u2 -r -- "$failures test(s) failed"
  exit 1
fi

print -r -- 'all badge tests passed'
