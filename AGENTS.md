# Agent instructions: install and verify this Neovim config

## Mission

Install this repository as `~/.config/nvim` on a Linux machine or VPS, then
verify that it loads and installs its pinned plugins.

## Safety

- Never overwrite or delete an existing `~/.config/nvim`. Move it to a
  timestamped backup first, or let `install.sh` do that.
- Never install OS packages or use `sudo` without explicit user permission.
- Never paste secrets, tokens, or keys into commands, files, or logs.
- Do not edit `lazy-lock.json`. It pins plugin revisions and must stay unchanged.

## Preconditions

- Linux with Neovim 0.11 or newer (`nvim --version | head -n 1`).
- Git access to `git@github.com:LekeneCedric/nvim-config.git` (SSH key) or the
  HTTPS URL with credentials, and a writable `~/.config` directory.

If Neovim is older than 0.11, prefer an official release unpacked into `~/.local`
without `sudo`. Ask the user for explicit permission before using `sudo` or
writing to `/usr/local`. Do not continue on 0.9 or 0.10.

## Procedure

1. Back up an existing config. `git clone` refuses a non-empty target directory,
   so handle it explicitly:

```bash
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
if [ -e "$CONFIG" ]; then
  mv "$CONFIG" "$CONFIG.bak.$(date +%Y%m%d-%H%M%S)"
fi
```

2. Clone:

```bash
git clone git@github.com:LekeneCedric/nvim-config.git "$CONFIG"
```

Use the HTTPS URL if SSH is unavailable.

3. Run the installer from the repo:

```bash
cd "$CONFIG"
bash install.sh
```

`install.sh` exits nonzero if the installed lockfile cannot be pinned to the repo
copy or if the file-open smoke test reports Lua errors. Do not continue on a
nonzero exit.

4. Re-run the dependency check:

```bash
./install.sh --check
```

5. Open `nvim` and run `:checkhealth`. This is the required health check. Report
   any errors or warnings about this config and required tools.

6. Run the headless startup and file-open smoke tests. Empty logs mean no
   startup Lua errors:

```bash
nvim --headless "+qa" 2> /tmp/nvim-startup.log
cat /tmp/nvim-startup.log
nvim --headless "+lua vim.g.ui_entered = true" "+edit /tmp/smoke.md" +qa 2> /tmp/nvim-file-open.log
cat /tmp/nvim-file-open.log
```

7. Open `nvim` once. The first launch installs Mason tools and treesitter
   parsers; this can take several minutes.

## Acceptance

- `nvim --version | head -n 1` reports 0.11 or newer, and `bash install.sh`
  exits 0. A nonzero exit means the lockfile or smoke test failed.
- `./install.sh --check` exits 0. Optional tool warnings are acceptable.
- `git diff --exit-code -- lazy-lock.json` shows no change.
- The file-open smoke test leaves empty stderr.
- The headless startup log is free of Lua errors.
- Interactive `:checkhealth` is clean and `:Lazy` shows all plugins installed.

## Troubleshooting

- SSH clone fails: use the HTTPS URL or configure a deploy key, then retry.
- Telescope cannot find `fd` on Debian/Ubuntu: the binary is `fdfind`; symlink it
  into `~/.local/bin/fd`.
- yazi is external. Install it from https://github.com/sxyazi/yazi; other features work without it.
- Clipboard over SSH uses OSC52 when xsel is absent. The terminal must support OSC52.
- A plugin fails to build: check that `make`, `cc`, and `unzip` are installed.
- `install.sh` exits with a lockfile diff: the installed plugins could not be
  pinned to the repo copy. Do not use the config; report the diff.
- `nvim --headless "+checkhealth" +qa` does not wait for the report and only
  prints `Running healthchecks...`. Use interactive `:checkhealth` or the startup
  smoke test above.

## Rollback

Stop Neovim. Move the config aside and rename the timestamped backup; the installer never deletes it.

```bash
CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
mv "$CONFIG" "$CONFIG.failed"
mv "$CONFIG.bak.YYYYMMDD-HHMMSS" "$CONFIG"
```

## Update

```bash
cd "${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
git pull
./install.sh
```
