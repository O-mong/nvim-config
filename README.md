# nvim-config

Neovim configuration built on [LazyVim](https://github.com/LazyVim/LazyVim) and [lazy.nvim](https://github.com/folke/lazy.nvim).

## Customization

- **Language Extras** (`lua/config/lazy.lua`) — none enabled in stock LazyVim:
  - `lang.clangd`: C/C++ LSP (`clangd`) and `clangd_extensions.nvim`
  - `lang.python`: Python LSP/linter (`pyright`, `ruff`) and virtualenv switcher (`venv-selector.nvim`)
  - `lang.rust`: `rustaceanvim` and `Cargo.toml` crate management (`crates.nvim`)
- **Colorscheme** (`lua/plugins/colorscheme.lua`, `lua/config/lazy.lua`)
  - Replaces LazyVim's default opaque `tokyonight` with `catppuccin` (`transparent_background = true`), letting the terminal background show through (also prioritized first in `install.colorscheme`)
- **Completion** (`lua/plugins/auto-completion.lua` — `saghen/blink.cmp`)
  - Overrides `keymap.preset = "default"` (default: `Ctrl+Y` accepts, `Ctrl+P`/`Ctrl+N` navigates, and `Enter`/`Tab` do not confirm) to use standard IDE / VS Code-style keybindings:

    | Key | Menu Open | Menu Closed |
    | --- | --- | --- |
    | `Up` / `Down` (Arrow keys) | Move to previous / next item | Normal cursor movement |
    | `Enter` | Confirm selected item | Insert newline |
    | `Tab` | Confirm selected item | Normal tab / indent |
    | `Ctrl+Space` | Toggle documentation popup | Open completion menu |

- **Command-line & Notifications** (`lua/plugins/noice.lua` — `folke/noice.nvim`)
  - Adds `rcarriga/nvim-notify` for notification rendering
  - Disables Noice LSP overrides (`lsp.progress`, `lsp.hover`, `lsp.signature` = `false`), reverting hover docs, signature help, and LSP progress to Neovim's native/default handlers instead of Noice popups
  - Keeps bottom search (`bottom_search`), centered command palette (`command_palette`), and split redirection for long messages (`long_message_to_split`); leaves `inc_rename` and `lsp_doc_border` disabled
- **Dashboard** (`lua/plugins/dashboard.lua` — `snacks.nvim`)
  - Replaces LazyVim's default startup logo with a custom `OMONGVIM` ASCII banner (`dashboard.preset.header`)
- **Mason Formatters** (`lua/plugins/mason.lua` — `mason-org/mason.nvim`)
  - Appends `clang-format`, `yamlfix`, and `yamlfmt` to `ensure_installed` for automatic C/C++ and YAML formatter installation on startup
- **Editor Options** (`lua/config/options.lua`)
  - Explicitly sets `timeoutlen = 300` (mapped key sequence timeout, vs. Neovim default `1000ms`) and `updatetime = 200` (`CursorHold` trigger and swap write interval, vs. Neovim default `4000ms`)

## Prerequisites

- **Required**: Neovim (`>= 0.11`), `git`
- **Recommended**: `ripgrep` (`rg`), `fd` (`fdfind`), `curl`, `unzip`, C compiler (`gcc` or `clang` for compiling Treesitter parsers), [Nerd Font](https://www.nerdfonts.com/)

```bash
# Arch Linux
sudo pacman -S neovim git ripgrep fd gcc curl unzip

# Ubuntu / Debian (install Neovim >= 0.11 separately)
sudo apt install git ripgrep fd-find build-essential curl unzip

# macOS
brew install neovim git ripgrep fd
```

## Installation

```bash
git clone https://github.com/O-mong/nvim-config.git
cd nvim-config
./install.sh [--restore]
```

### `install.sh` Behavior

- Symlinks the repository root to `${XDG_CONFIG_HOME:-$HOME/.config}/nvim` (no-op if already linked)
- Backs up any existing file, directory, or symlink to `.backup.<YYYYMMDD_HHMMSS>` before linking
- Checks for required and recommended CLI tools
- `--restore`: runs `nvim --headless "+Lazy! restore" +qa` to sync plugins to `lazy-lock.json` (manual equivalent: `:Lazy restore`)

## Core & Supporting Files

- `init.lua`: entry point loading `config.lazy`
- `lua/config/lazy.lua`: bootstraps `lazy.nvim` (`stable`, `--filter=blob:none`) into `stdpath("data")/lazy/lazy.nvim` and prepends it to `runtimepath` (`rtp`); loads specs in order `LazyVim/LazyVim` -> Language Extras -> `lua/plugins/`; retains LazyVim starter defaults (`defaults.lazy = false`, `defaults.version = false`, silent update `checker`, disabled built-in `rtp` plugins `gzip`, `tarPlugin`, `tohtml`, `tutor`, `zipPlugin`)
- `lua/config/keymaps.lua`, `lua/config/autocmds.lua`: no custom overrides (LazyVim defaults loaded on `VeryLazy`)
- `lazy-lock.json`: lockfile pinning 37 plugin branches and commit hashes
- `lazyvim.json`: LazyVim version (`8`) and `NEWS.md` metadata
- `.neoconf.json`: enables `neodev` (`library.enabled`, `library.plugins`) and `lua_ls`
- `stylua.toml`: StyLua formatting rules (`indent_type = "Spaces"`, `indent_width = 2`, `column_width = 120`)

## License

[Apache-2.0](LICENSE)
