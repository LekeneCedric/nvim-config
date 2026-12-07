#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd -P)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"

CHECK_ONLY=0
REQUIRED_FAILED=0
NVIM_BIN=""
LOCK_SNAPSHOT=""
SMOKE_DIR=""

cleanup() {
  if [[ -n "$LOCK_SNAPSHOT" && -f "$LOCK_SNAPSHOT" ]]; then
    if [[ -d "$CONFIG_DIR" ]]; then
      cp "$LOCK_SNAPSHOT" "$CONFIG_DIR/lazy-lock.json" 2>/dev/null || true
    fi
    rm -f "$LOCK_SNAPSHOT"
  fi
  if [[ -n "$SMOKE_DIR" && -d "$SMOKE_DIR" ]]; then
    rm -rf "$SMOKE_DIR"
  fi
}
trap cleanup EXIT

usage() {
  cat <<'EOF'
Usage: install.sh [--check]

  (no option)  Check dependencies, copy this config to ~/.config/nvim
               (backing up any existing config), and install pinned plugins.
  --check      Check dependencies only. Makes no changes.
EOF
}

log() { printf '%s\n' "$*"; }
ok() { printf '  [ok]   %s\n' "$*"; }
warn() { printf '  [warn] %s\n' "$*"; }
fail() { printf '  [fail] %s\n' "$*"; }

check_required() {
  log "Required:"

  if command -v nvim >/dev/null 2>&1; then
    NVIM_BIN="$(command -v nvim)"
    local version_line major minor
    version_line="$("$NVIM_BIN" --version 2>/dev/null | sed -n '1p')"
    if [[ "$version_line" =~ ^NVIM\ v([0-9]+)\.([0-9]+) ]]; then
      major="${BASH_REMATCH[1]}"
      minor="${BASH_REMATCH[2]}"
      if (( major > 0 || (major == 0 && minor >= 11) )); then
        ok "nvim ${major}.${minor} (>= 0.11) at ${NVIM_BIN}"
      else
        fail "nvim ${major}.${minor} is too old (need >= 0.11)"
        printf '         Install a release: https://github.com/neovim/neovim/releases\n'
        REQUIRED_FAILED=1
      fi
    else
      fail "could not parse the Neovim version from: ${version_line}"
      REQUIRED_FAILED=1
    fi
  else
    fail "nvim not found (need >= 0.11)"
    printf '         Install a release: https://github.com/neovim/neovim/releases\n'
    REQUIRED_FAILED=1
  fi

  if command -v git >/dev/null 2>&1; then
    ok "git at $(command -v git)"
  else
    fail "git not found"
    printf '         apt/dnf/pacman: git\n'
    REQUIRED_FAILED=1
  fi
}

check_optional() {
  local name="$1" binary="$2" purpose="$3" hint="$4"
  if command -v "$binary" >/dev/null 2>&1; then
    ok "$name: $purpose"
  else
    warn "$name missing: $purpose"
    printf '         %s\n' "$hint"
  fi
}

check_recommended() {
  log "Recommended (optional, this script never installs them):"

  check_optional "ripgrep (rg)" rg "Telescope live grep" \
    "apt/dnf/pacman: ripgrep"

  if command -v fd >/dev/null 2>&1; then
    ok "fd: Telescope file finding"
  elif command -v fdfind >/dev/null 2>&1; then
    ok "fd: Telescope file finding (installed as fdfind)"
    printf '         Debian/Ubuntu names the binary fdfind; symlink it as fd if a plugin asks for fd\n'
  else
    warn "fd missing: Telescope file finding"
    printf '         apt: fd-find (binary is fdfind); dnf/pacman: fd; or https://github.com/sharkdp/fd\n'
  fi

  check_optional "fzf" fzf "Telescope fuzzy pickers" \
    "apt/dnf/pacman: fzf"
  check_optional "make" make "builds telescope-fzf-native.nvim" \
    "apt/dnf/pacman: make"
  check_optional "C compiler (cc)" cc "builds native plugins and treesitter parsers" \
    "apt: build-essential; dnf: gcc; pacman: base-devel"
  check_optional "unzip" unzip "Mason archive extraction" \
    "apt/dnf/pacman: unzip"
  check_optional "curl" curl "Mason downloads" \
    "apt/dnf/pacman: curl"
  check_optional "node" node "runtime for some language servers" \
    "apt: nodejs; or https://nodejs.org"
  check_optional "npm" npm "installs some language servers" \
    "apt: npm; or https://nodejs.org"
  check_optional "go" go "Go language server tooling" \
    "apt/dnf/pacman: go; or https://go.dev/dl/"
  check_optional "yazi" yazi "external file manager for yazi.nvim" \
    "https://github.com/sxyazi/yazi"
  check_optional "lazygit" lazygit "optional Git TUI" \
    "https://github.com/jesseduffield/lazygit"
  check_optional "xsel" xsel "X11 clipboard; SSH sessions fall back to OSC52" \
    "apt/dnf/pacman: xsel"
}

# Print a physical absolute path, creating the parent directory if needed.
canonical_dir() {
  local path="$1" parent
  if [[ -d "$path" ]]; then
    (cd "$path" && pwd -P)
    return
  fi
  parent="$(dirname "$path")"
  mkdir -p "$parent"
  printf '%s/%s\n' "$(cd "$parent" && pwd -P)" "$(basename "$path")"
}

install_config() {
  local source_real target_real backup

  source_real="$(cd "$SCRIPT_DIR" && pwd -P)"
  target_real="$(canonical_dir "$CONFIG_DIR")"

  if [[ "$source_real" == "$target_real" ]]; then
    log "Config is already at $CONFIG_DIR; skipping copy."
  else
    if [[ -e "$CONFIG_DIR" ]]; then
      local timestamp suffix
      timestamp="$(date +%Y%m%d-%H%M%S)"
      backup="${CONFIG_DIR}.bak.${timestamp}"
      suffix=1
      while [[ -e "$backup" ]]; do
        backup="${CONFIG_DIR}.bak.${timestamp}-${suffix}"
        suffix=$((suffix + 1))
      done
      mv "$CONFIG_DIR" "$backup"
      log "Backed up existing config to $backup"
    fi
    cp -a "$SCRIPT_DIR/." "$CONFIG_DIR/"
    log "Copied config from $SCRIPT_DIR to $CONFIG_DIR"
  fi
}

case "${1:-}" in
  --check) CHECK_ONLY=1 ;;
  -h|--help) usage; exit 0 ;;
  "") ;;
  *) printf 'Unknown argument: %s\n\n' "$1" >&2; usage >&2; exit 2 ;;
esac
if (( $# > 1 )); then
  printf 'Too many arguments.\n\n' >&2
  usage >&2
  exit 2
fi

check_required
printf '\n'
check_recommended
printf '\n'

if (( CHECK_ONLY )); then
  if (( REQUIRED_FAILED )); then
    log "Check failed: install the required dependencies above."
    exit 1
  fi
  log "Check passed: required dependencies are present. No config changes made."
  exit 0
fi

if (( REQUIRED_FAILED )); then
  log "Aborting: install the required dependencies above." >&2
  exit 1
fi

install_config

LOCK_SNAPSHOT="$(mktemp)"
cp "$SCRIPT_DIR/lazy-lock.json" "$LOCK_SNAPSHOT"

log "Restoring plugins from lazy-lock.json (pass 1 of 2)..."
"$NVIM_BIN" --headless "+Lazy! restore" +qa

cp "$LOCK_SNAPSHOT" "$CONFIG_DIR/lazy-lock.json"

log "Restoring pinned commits (pass 2 of 2)..."
"$NVIM_BIN" --headless "+Lazy! restore" +qa

if ! cmp -s "$LOCK_SNAPSHOT" "$CONFIG_DIR/lazy-lock.json"; then
  log "ERROR: installed lazy-lock.json does not match the repository lockfile." >&2
  diff -u "$LOCK_SNAPSHOT" "$CONFIG_DIR/lazy-lock.json" >&2 || true
  exit 1
fi
log "Installed lockfile matches the repository."

SMOKE_DIR="$(mktemp -d)"
SMOKE_FILE="$SMOKE_DIR/smoke.md"
: > "$SMOKE_FILE"

log "Running file-open smoke test..."
if ! "$NVIM_BIN" --headless "+lua vim.g.ui_entered = true" "+edit $SMOKE_FILE" +qa 2> "$SMOKE_DIR/stderr.log"; then
  log "ERROR: Neovim exited nonzero during the file-open smoke test." >&2
  cat "$SMOKE_DIR/stderr.log" >&2
  exit 1
fi

if grep -Eq 'Error executing lua|Failed to run|E5108|stack traceback' "$SMOKE_DIR/stderr.log"; then
  log "ERROR: file-open smoke test reported Lua errors." >&2
  cat "$SMOKE_DIR/stderr.log" >&2
  exit 1
fi
log "File-open smoke test passed."

cat <<'EOF'

Next steps:
  1. Run: nvim
     The first launch installs Mason tools and treesitter parsers. This can take a while.
  2. Check health inside Neovim: :checkhealth
  3. Update later: git pull && nvim --headless "+Lazy! restore" +qa
EOF
