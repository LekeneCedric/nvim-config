# nvim-config

A portable Neovim config based on NvChad v2.5. Plugin versions are pinned in
`lazy-lock.json`, so every machine gets the same plugin revisions. Requires
Neovim 0.11 or newer.

## Quick install

Back up an existing config, clone this repo into place, and run the installer:

```bash
if [ -d "$HOME/.config/nvim" ]; then
  mv "$HOME/.config/nvim" "$HOME/.config/nvim.bak.$(date +%Y%m%d-%H%M%S)"
fi
git clone git@github.com:LekeneCedric/nvim-config.git "$HOME/.config/nvim"
cd "$HOME/.config/nvim"
./install.sh
```

Use the HTTPS URL if the machine has no GitHub SSH key. Run `./install.sh --check`
first for a dependency report that changes nothing. The installer also backs up
any existing config itself, copies the config into `$XDG_CONFIG_HOME/nvim`
(default `~/.config/nvim`) when run from a clone elsewhere, and restores the
lockfile in two passes. It fails if the installed lockfile cannot be pinned to
this repository, and it runs a file-open smoke test before reporting success.

## Agent install

Coding agents should follow [AGENTS.md](AGENTS.md). It contains the deterministic
clone, install, and verification procedure for a fresh Linux machine or VPS.

## Requirements

Required:

- Neovim 0.11 or newer.
- git.

Recommended:

| Tool | Purpose |
| --- | --- |
| ripgrep (`rg`) | Telescope live grep |
| fd (`fd`, or `fdfind` on Debian/Ubuntu) | Telescope file finding |
| make and a C compiler (`cc`) | Build telescope-fzf-native and treesitter parsers |
| unzip and curl | Mason downloads and archive extraction |
| node and npm | Some language servers |
| go | Go language server tooling |
| yazi | External file manager used by the yazi plugin |
| fzf | Telescope fuzzy pickers |
| lazygit | Optional Git TUI |
| xsel | X11 clipboard; without it, SSH sessions use OSC52 |

On Debian/Ubuntu the fd package installs the binary as `fdfind`. Symlink it if a
plugin expects `fd`:

```bash
mkdir -p ~/.local/bin
ln -s "$(command -v fdfind)" ~/.local/bin/fd
```

`install.sh` never installs system packages. Missing optional tools are reported
with install hints.

## Verify

Open `nvim` and run `:checkhealth`. This is the required health check. It reports
missing tools and startup errors.

Check dependencies without changing the config:

```bash
./install.sh --check
```

Confirm the installed lockfile matches this repository:

```bash
git diff --exit-code -- lazy-lock.json
```

No output means the lockfile is unchanged. The installer restores it in two
passes and fails if the installed copy cannot be pinned.

Check startup and plugin config with a file open:

```bash
nvim --headless "+lua vim.g.ui_entered = true" "+edit /tmp/smoke.md" +qa
```

No output means no startup Lua errors. For a startup check without opening a
file:

```bash
nvim --headless "+qa" 2> /tmp/nvim-startup.log
cat /tmp/nvim-startup.log
```

## Update

```bash
cd ~/.config/nvim
git pull
./install.sh
```

## Portability changes vs the original desktop config

- lazy.nvim uses its default HTTPS plugin URLs instead of forcing
  `git@github.com:` SSH URLs.
- The xsel clipboard table is set only when `xsel` exists. Over SSH it falls back
  to OSC52, and otherwise the default is left alone.
- Wakatime loads only when `~/.wakatime.cfg` exists.
- The original `lua/chadrc.lua` had a trailing comma that made the file fail to
  compile. NvChad loads it with `pcall(require, "chadrc")`, which silently ignored
  the error, so the catppuccin theme and chadrc settings were not applied. This
  export removes the comma. The live desktop config was not modified.

## Known notes

- The first launch installs Mason tools: lua-language-server, gopls, gofumpt,
  goimports-reviser, clangd, typescript-language-server, angular-language-server,
  tailwindcss-language-server, html-lsp, css-lsp, emmet-ls, eslint-lsp,
  prettierd, intelephense, pint, and buf. This can take a while.
- yazi is an external binary and is not installed by this repo.
- The `<leader>mp` mapping expects markdown-preview.nvim, which is not in the
  plugin list.
- `lua/configs/custom_lspconfig.lua` is not wired into startup.

## Rollback

The installer moves any existing config to
`${XDG_CONFIG_HOME:-$HOME/.config}/nvim.bak.YYYYMMDD-HHMMSS`. To roll back, move
the current directory aside and rename the timestamped backup to `nvim`.

## License

Unlicense. See [LICENSE](LICENSE).
