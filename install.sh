#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET="$CONFIG_DIR/nvim"
RESTORE_PLUGINS=false

for arg in "$@"; do
  case "$arg" in
    --restore)
      RESTORE_PLUGINS=true
      ;;
    -h|--help)
      cat <<'EOF'
Usage: ./install.sh [OPTIONS]

Symlinks this Neovim configuration directory to ~/.config/nvim (or $XDG_CONFIG_HOME/nvim).
Existing configuration is safely backed up before linking.

Options:
  --restore    Run headless `:Lazy! restore` after linking to install locked plugin versions
  -h, --help   Show this help message
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Run './install.sh --help' for usage." >&2
      exit 1
      ;;
  esac
done

mkdir -p "$CONFIG_DIR"

# Link configuration directory
if [ -L "$TARGET" ] && [ "$(readlink -f "$TARGET")" = "$(readlink -f "$SCRIPT_DIR")" ]; then
  echo "[OK] Already linked: $TARGET -> $SCRIPT_DIR"
else
  if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
    BACKUP="${TARGET}.backup.$(date +%Y%m%d_%H%M%S)"
    echo "[BACKUP] Moving existing $TARGET -> $BACKUP"
    mv "$TARGET" "$BACKUP"
  fi
  ln -s "$SCRIPT_DIR" "$TARGET"
  echo "[LINKED] $TARGET -> $SCRIPT_DIR"
fi

# Check required / recommended system tools
echo ""
echo "Checking system dependencies..."
MISSING_REQUIRED=()
MISSING_OPTIONAL=()

for cmd in nvim git; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    MISSING_REQUIRED+=("$cmd")
  fi
done

for cmd in rg curl unzip; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    MISSING_OPTIONAL+=("$cmd")
  fi
done

if ! command -v fd >/dev/null 2>&1 && ! command -v fdfind >/dev/null 2>&1; then
  MISSING_OPTIONAL+=("fd")
fi

if ! command -v gcc >/dev/null 2>&1 && ! command -v clang >/dev/null 2>&1; then
  MISSING_OPTIONAL+=("gcc or clang (for treesitter)")
fi

if [ ${#MISSING_REQUIRED[@]} -gt 0 ]; then
  echo "[WARN] Missing required tools: ${MISSING_REQUIRED[*]}"
fi

if [ ${#MISSING_OPTIONAL[@]} -gt 0 ]; then
  echo "[INFO] Missing recommended tools: ${MISSING_OPTIONAL[*]}"
fi

if [ ${#MISSING_REQUIRED[@]} -eq 0 ] && [ ${#MISSING_OPTIONAL[@]} -eq 0 ]; then
  echo "[OK] All required and recommended tools are installed."
fi

# Optionally restore locked plugins
if [ "$RESTORE_PLUGINS" = true ]; then
  if command -v nvim >/dev/null 2>&1; then
    echo ""
    echo "Restoring plugins from lazy-lock.json..."
    nvim --headless "+Lazy! restore" +qa
    echo "[OK] Plugins restored."
  else
    echo "[ERROR] Cannot restore plugins because 'nvim' is not installed." >&2
    exit 1
  fi
else
  echo ""
  echo "Done! Launch Neovim with 'nvim', or restore exact locked plugin versions with:"
  echo "  nvim --headless \"+Lazy! restore\" +qa"
fi
