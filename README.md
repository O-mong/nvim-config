# nvim-config

Neovim configuration built on [LazyVim](https://github.com/LazyVim/LazyVim) and [lazy.nvim](https://github.com/folke/lazy.nvim).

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

## Configuration

### Core (`init.lua`, `lua/config/`)

- `init.lua`: entry point loading `config.lazy`
- `lua/config/lazy.lua`
  - Bootstraps `lazy.nvim` (`stable` branch, `--filter=blob:none`) into `stdpath("data")/lazy/lazy.nvim` and prepends it to `runtimepath` (`rtp`)
  - Spec load order: `LazyVim/LazyVim` -> Language Extras -> `lua/plugins/`
  - Language Extras (`lazyvim.plugins.extras.*`):
    - `lang.clangd`: C/C++ (`clangd`, `clangd_extensions.nvim`)
    - `lang.python`: Python (`pyright`, `ruff`, `venv-selector.nvim`)
    - `lang.rust`: Rust (`rustaceanvim`, `crates.nvim`)
  - Defaults: `defaults.lazy = false`, `defaults.version = false` (tracks latest commits), `install.colorscheme = { "catppuccin", "tokyonight", "habamax" }`
  - Update checker: `checker.enabled = true`, `checker.notify = false`
  - Disabled built-in `rtp` plugins (`disabled_plugins`): `gzip`, `tarPlugin`, `tohtml`, `tutor`, `zipPlugin`
- `lua/config/options.lua`
  - `vim.opt.timeoutlen = 300` (mapped key sequence timeout, ms)
  - `vim.opt.updatetime = 200` (`CursorHold` trigger and swap file write interval, ms)
- `lua/config/keymaps.lua`, `lua/config/autocmds.lua`: no custom overrides (loaded on `VeryLazy`)

### Plugins (`lua/plugins/`)

- `colorscheme.lua`: `catppuccin/nvim` (`transparent_background = true`), sets `LazyVim` `colorscheme = "catppuccin"`
- `auto-completion.lua`: `saghen/blink.cmp` (`keymap.preset = "default"` with custom keymaps)

  | Key | Action |
  | --- | --- |
  | `<Up>` | `select_prev`, `fallback` |
  | `<Down>` | `select_next`, `fallback` |
  | `<CR>`, `<Tab>` | `accept`, `fallback` |
  | `<C-space>` | `show`, `show_documentation`, `hide_documentation` |

- `noice.lua`: `folke/noice.nvim` (dependency: `rcarriga/nvim-notify`)
  - Enabled `presets`: `bottom_search`, `command_palette`, `long_message_to_split`
  - Disabled `presets`: `inc_rename`, `lsp_doc_border`
  - Disabled LSP UI (`enabled = false`): `lsp.progress`, `lsp.hover`, `lsp.signature`
- `dashboard.lua`: sets custom `OMONGVIM` ASCII art in `snacks.nvim` `dashboard.preset.header`
- `mason.lua`: registers `clang-format`, `yamlfix`, and `yamlfmt` in `mason-org/mason.nvim` `ensure_installed` (auto-installed on Neovim startup)

### Other Files

- `lazy-lock.json`: plugin lockfile pinning 37 plugin branches and commit hashes
- `lazyvim.json`: LazyVim version (`8`) and `NEWS.md` metadata
- `.neoconf.json`: enables `neodev` (`library.enabled`, `library.plugins`) and `lua_ls`
- `stylua.toml`: StyLua formatting rules (`indent_type = "Spaces"`, `indent_width = 2`, `column_width = 120`)

## License

[Apache-2.0](LICENSE)
