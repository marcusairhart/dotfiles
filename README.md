# Dotfiles

Personal configuration files for development tools and editors.

## Overview

This repository contains synchronized configuration for:
- **VS Code** - settings, keybindings, snippets, and extensions
- **Zed** - configuration (best-effort, as Zed may use cloud sync)
- **EditorConfig** - shared formatting rules across all editors

## Structure

```
dotfiles/
├── .editorconfig              # Cross-editor formatting rules
├── README.md                  # This file
└── editors/
    ├── sync-editors-macos.sh  # Sync script for macOS
    ├── vscode/
    │   ├── settings.json      # VS Code settings
    │   ├── keybindings.json   # VS Code keybindings
    │   ├── snippets/          # VS Code snippets
    │   └── extensions.txt     # List of VS Code extensions
    └── zed/                   # Zed configuration (populated by sync script)
```

## Installation

### Prerequisites

- macOS (the sync script is macOS-specific)
- VS Code installed with the `code` CLI in PATH
  - To install: Open VS Code → Command Palette (Cmd+Shift+P) → "Shell Command: Install 'code' command in PATH"
- Zed (optional)

### First-Time Setup

1. **Clone this repository** (or use your existing dotfiles):
   ```bash
   git clone <your-repo-url> ~/dotfiles
   cd ~/dotfiles
   ```

2. **Export your current VS Code configuration** (optional, if you already have settings you want to keep):
   ```bash
   # Back up your current settings manually if desired
   cp ~/Library/Application\ Support/Code/User/settings.json ~/vscode-settings-backup.json
   cp ~/Library/Application\ Support/Code/User/keybindings.json ~/vscode-keybindings-backup.json
   ```

3. **Run the sync script**:
   ```bash
   cd editors
   chmod +x sync-editors-macos.sh
   ./sync-editors-macos.sh
   ```

   The script will:
   - Export your current VS Code extensions to `editors/vscode/extensions.txt`
   - Ask before linking each config file (settings, keybindings, snippets)
   - Back up any existing files to `~/dotfiles-backup/editors-<timestamp>/`
   - Create symlinks from your VS Code user directory to the dotfiles
   - Optionally install extensions from the extensions list
   - Attempt to locate and copy Zed configuration

4. **Commit your changes**:
   ```bash
   git add .
   git commit -m "Initial dotfiles setup"
   git push
   ```

## Usage

### Syncing on a New Machine

1. Clone this repository:
   ```bash
   git clone <your-repo-url> ~/dotfiles
   cd ~/dotfiles/editors
   ```

2. Run the sync script in apply mode:
   ```bash
   chmod +x sync-editors-macos.sh
   ./sync-editors-macos.sh --apply
   ```

   This will automatically link all configs and install extensions without prompting.

### Updating Your Dotfiles

After you make changes to VS Code settings, keybindings, or install new extensions:

```bash
cd ~/dotfiles/editors
./sync-editors-macos.sh
```

The script will:
- Update `extensions.txt` with your current extensions
- Any changes to settings/keybindings are automatically reflected (because they're symlinked)

Then commit and push:
```bash
git add .
git commit -m "Update VS Code config"
git push
```

### Manual Commands

**Export VS Code extensions:**
```bash
code --list-extensions > editors/vscode/extensions.txt
```

**Install extensions from list:**
```bash
cat editors/vscode/extensions.txt | grep -v '^#' | xargs -L 1 code --install-extension
```

**VS Code config location on macOS:**
- Settings: `~/Library/Application Support/Code/User/settings.json`
- Keybindings: `~/Library/Application Support/Code/User/keybindings.json`
- Snippets: `~/Library/Application Support/Code/User/snippets/`

## Notes

### EditorConfig

The `.editorconfig` file in the root of this repository provides consistent formatting rules across all editors that support EditorConfig (VS Code, Zed, and many others).

To use it in your projects:
1. Copy `.editorconfig` to your project root
2. Install the EditorConfig extension in VS Code (it's included in `extensions.txt`)
3. Both VS Code and Zed will automatically respect these rules

### Zed

Zed may use cloud-based sync for settings. The sync script attempts to locate and copy local Zed configuration, but:
- If Zed uses a cloud account, you may need to sign in on new machines
- The script looks for Zed config in common macOS locations
- Manual configuration may be needed for Zed-specific settings

### VS Code Variants

If you use VS Code variants (VSCodium, VS Code Insiders), you'll need to:
- Adjust paths in the sync script
- Export/import extensions separately for each variant

## Customization

### Adding More Editors

To add more editors to the sync:
1. Create a new directory under `editors/` (e.g., `editors/sublime/`)
2. Add config files to that directory
3. Update `sync-editors-macos.sh` to handle the new editor

### Modifying Settings

Since the configs are symlinked:
- Changes in VS Code are automatically reflected in the dotfiles
- After making changes, commit and push them to sync across machines

## Troubleshooting

**"code: command not found"**
- Install the VS Code CLI: Open VS Code → Command Palette → "Shell Command: Install 'code' command in PATH"

**Symlinks not working**
- The script backs up existing files before creating symlinks
- Check `~/dotfiles-backup/editors-<timestamp>/` for your backed-up files

**Extensions not installing**
- Ensure you're connected to the internet
- Some extensions may require manual installation or authentication

**Zed config not found**
- Zed may use cloud sync instead of local files
- Check Zed's preferences for sync settings
- Manually copy any local Zed config if needed

## License

This is a personal dotfiles repository. Feel free to fork and adapt to your needs.