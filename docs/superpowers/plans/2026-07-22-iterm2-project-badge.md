# iTerm2 Project Badge Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build an installable zsh integration that renders a per-session iTerm2 Badge with the current directory name and Git branch.

**Architecture:** A small zsh library formats the current session label and emits iTerm2's `SetBadgeFormat` escape sequence only inside iTerm2. Thin install and uninstall scripts manage a uniquely marked `~/.zshrc` block. Tests execute the library in isolated temporary Git repositories and use a fake stdout capture to assert observable output.

**Tech Stack:** POSIX-compatible shell utilities, zsh, Git, iTerm2 OSC 1337 control sequence, shell test runner.

---

## File structure

- `iterm2-project-badge.zsh`: single responsibility: detect context, build badge content, emit a control sequence.
- `install.sh`: single responsibility: install the library and register it in `.zshrc` idempotently.
- `uninstall.sh`: single responsibility: remove the registration and installed library.
- `tests/test_badge.zsh`: executable zsh test suite for badge generation and environment gating.
- `tests/test_install.sh`: executable shell test suite for idempotent installation and scoped removal.
- `README.md`: user installation and iTerm2 appearance instructions.

### Task 1: Test and implement badge formatting

**Files:**
- Create: `tests/test_badge.zsh`
- Create: `iterm2-project-badge.zsh`

- [ ] **Step 1: Write a failing test for an ordinary Git branch**

```zsh
expected=$(printf 'demo\ngit: main' | base64 | tr -d '\n')
assert_contains "$output" "SetBadgeFormat=$expected"
```

- [ ] **Step 2: Run it to verify it fails**

Run: `zsh tests/test_badge.zsh`

Expected: non-zero exit because the integration file does not exist.

- [ ] **Step 3: Implement the smallest badge formatter and emitter**

```zsh
iterm2_project_badge_update() {
  [[ "$TERM_PROGRAM" == "iTerm.app" ]] || return 0
  # derive directory and Git ref, then write one OSC 1337 sequence
}
```

- [ ] **Step 4: Run the formatter test to verify it passes**

Run: `zsh tests/test_badge.zsh`

Expected: exit 0.

### Task 2: Cover fallback behavior

**Files:**
- Modify: `tests/test_badge.zsh`
- Modify: `iterm2-project-badge.zsh`

- [ ] **Step 1: Write failing tests for a non-Git directory, detached HEAD, names with spaces, and a non-iTerm environment**

- [ ] **Step 2: Run `zsh tests/test_badge.zsh` and observe the new failures**

- [ ] **Step 3: Add only the fallback logic required by the tests**

- [ ] **Step 4: Run `zsh tests/test_badge.zsh` and confirm every case passes**

### Task 3: Test and implement idempotent installation

**Files:**
- Create: `tests/test_install.sh`
- Create: `install.sh`
- Create: `uninstall.sh`

- [ ] **Step 1: Write a failing test that installs twice into a temporary home directory and finds one marked zshrc block**

- [ ] **Step 2: Run `sh tests/test_install.sh` and verify it fails because installers are missing**

- [ ] **Step 3: Implement the minimal installer and uninstall scripts using `ITERM2_PROJECT_BADGE_HOME` as a test-only home override**

- [ ] **Step 4: Run `sh tests/test_install.sh` and confirm install idempotence and scoped uninstall pass**

### Task 4: Document installation and visual setup

**Files:**
- Create: `README.md`

- [ ] **Step 1: Document prerequisites and `./install.sh`**
- [ ] **Step 2: Document iTerm2 Profile > General > Badge configuration: top-right placement, maximum width, bold system font, and high-contrast cyan color**
- [ ] **Step 3: Document examples and uninstall command**
- [ ] **Step 4: Run the full verification suite**

Run: `zsh tests/test_badge.zsh && sh tests/test_install.sh && zsh -n iterm2-project-badge.zsh && sh -n install.sh && sh -n uninstall.sh`

Expected: exit 0.
