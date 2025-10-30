#!/usr/bin/env sh
# Sync VS Code and Zed user config from/to ~/dotfiles/editors
# Usage:
#   ./sync-editors-macos.sh         # interactive (will ask before overwriting)
#   ./sync-editors-macos.sh --apply # non-interactive (apply changes)
set -eu

# --- Configuration ---
# Your dotfiles directory for editor configs.
# Assumes this script is in `dotfiles/editors/`.
DOTFILES_DIR="$(dirname "$0")"

# Where to move existing configs before creating symlinks.
BACKUP_DIR="${HOME}/dotfiles-backup/editors-$(date +%Y%m%d%H%M%S)"

# --- State ---
APPLY=false
for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=true ;;
    *) echo "Unknown argument: $arg" >&2; exit 1 ;;
  esac
done

echo "Dotfiles dir: $DOTFILES_DIR"
echo "Backup dir:   $BACKUP_DIR"
mkdir -p "$DOTFILES_DIR"
mkdir -p "$BACKUP_DIR"

# --- Helper Functions ---
# backup_and_link "/path/to/dotfile" "/path/to/target"
backup_and_link() {
  src="$1"
  dest="$2"

  # Ensure the source file exists in dotfiles.
  if [ ! -e "$src" ]; then
    echo "Skipping (source not found): $src"
    return
  fi

  # Back up the destination if it exists (as a file or symlink).
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    echo "Backing up existing: $dest -> $BACKUP_DIR"
    # Ensure backup destination directory exists.
    mkdir -p "$(dirname "$BACKUP_DIR/$dest")"
    mv "$dest" "$BACKUP_DIR/$dest"
  fi

  # Create the parent directory for the symlink if it doesn't exist.
  mkdir -p "$(dirname "$dest")"

  # Create the symlink.
  ln -s "$src" "$dest"
  echo "Linked: $dest -> $src"
}

# maybe_link "/path/to/dotfile" "/path/to/target" "Description"
maybe_link() {
  src="$1"
  dest="$2"
  desc="$3"

  if [ ! -e "$src" ]; then
    echo "Skipping (no source dotfile): $src"
    return
  fi

  if [ "$APPLY" = false ]; then
    printf "Link %s from %s? [y/N] " "$desc" "$src"
    read -r ans
    case "$ans" in
      [Yy]*) ;;
      *) echo "Skipped."; return ;;
    esac
  fi
  backup_and_link "$src" "$dest"
}

# ==============================================================================
# VS Code
# ==============================================================================
echo
echo "== VS Code =="

VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
VSCODE_DOTFILES="$DOTFILES_DIR/vscode"

if [ ! -d "$VSCODE_USER_DIR" ]; then
  echo "Warning: VS Code user folder not found at '$VSCODE_USER_DIR'."
  echo "Skipping VS Code sync."
else
  echo "Found VS Code user folder: $VSCODE_USER_DIR"
  mkdir -p "$VSCODE_DOTFILES"

  # --- Export Extensions ---
  if command -v code >/dev/null 2>&1; then
    EXTENSIONS_FILE="$VSCODE_DOTFILES/extensions.txt"
    echo "Exporting current VS Code extensions to: $EXTENSIONS_FILE"
    code --list-extensions > "$EXTENSIONS_FILE"
  else
    echo "Warning: 'code' CLI not found in PATH."
    echo "To install, open VS Code -> Command Palette (Cmd+Shift+P) -> 'Shell Command: Install 'code' command in PATH'"
  fi

  # --- Link Config Files ---
  maybe_link "$VSCODE_DOTFILES/settings.json" "$VSCODE_USER_DIR/settings.json" "VS Code settings.json"
  maybe_link "$VSCODE_DOTFILES/keybindings.json" "$VSCODE_USER_DIR/keybindings.json" "VS Code keybindings.json"
  maybe_link "$VSCODE_DOTFILES/snippets" "$VSCODE_USER_DIR/snippets" "VS Code snippets directory"

  # --- Install Extensions ---
  if command -v code >/dev/null 2>&1 && [ -f "$VSCODE_DOTFILES/extensions.txt" ]; then
    if [ "$APPLY" = false ]; then
      printf "Install extensions from %s? [y/N] " "$VSCODE_DOTFILES/extensions.txt"
      read -r ans
      case "$ans" in
        [Yy]*) ;;
        *) echo "Skipped installing extensions."; false || true ;; # Using `false || true` to avoid script exit on 'n'
      esac
    fi

    if [ -z "${ans-}" ] || [ "$APPLY" = true ] || [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
        echo "Installing extensions..."
        while IFS= read -r ext; do
          if [ -n "$ext" ]; then
            echo "Installing: $ext"
            code --install-extension "$ext" --force || echo "  -> Failed to install $ext (already installed or error)."
          fi
        done < "$VSCODE_DOTFILES/extensions.txt"
    fi
  fi
fi

# ==============================================================================
# Zed (Best-Effort)
# ==============================================================================
echo
echo "== Zed (best-effort) =="
ZED_SEARCH_DIR="$HOME/Library/Application Support"
ZED_DOTFILES="$DOTFILES_DIR/zed"
ZED_CANDIDATE=""

# Zed's path can vary. Common paths on macOS.
if [ -d "$ZED_SEARCH_DIR/Zed" ]; then
    ZED_CANDIDATE="$ZED_SEARCH_DIR/Zed"
elif [ -d "$ZED_SEARCH_DIR/dev.zed.Zed" ]; then
    ZED_CANDIDATE="$ZED_SEARCH_DIR/dev.zed.Zed"
fi

if [ -z "$ZED_CANDIDATE" ]; then
  echo "No standard Zed config folder found under '$ZED_SEARCH_DIR'."
  echo "Zed may rely on cloud sync. If you have local settings, you may need to copy them manually."
else
  echo "Found Zed directory: $ZED_CANDIDATE"

  if [ "$APPLY" = false ]; then
    printf "Copy contents of %s into %s? [y/N] " "$ZED_CANDIDATE" "$ZED_DOTFILES"
    read -r ans
    case "$ans" in
      [Yy]*) ;;
      *) echo "Skipped Zed config copy."; false || true ;;
    esac
  fi

  if [ -z "${ans-}" ] || [ "$APPLY" = true ] || [ "$ans" = "y" ] || [ "$ans" = "Y" ]; then
    echo "Copying Zed config..."
    # Using rsync is safer and more efficient than cp
    rsync -av --delete "$ZED_CANDIDATE/" "$ZED_DOTFILES/"
    echo "Copied $ZED_CANDIDATE -> $ZED_DOTFILES"
  fi
fi

# ==============================================================================
# Completion
# ==============================================================================
echo
echo "Done."
echo " - Dotfiles are sourced from: $DOTFILES_DIR"
echo " - Backups of any overwritten files are in: $BACKUP_DIR"
echo
echo "Next steps:"
echo " - Restart VS Code and/or Zed to see changes."
echo " - Commit any changes in '$DOTFILES_DIR' to your Git repository."
