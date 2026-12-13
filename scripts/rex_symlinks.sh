#!/bin/zsh

# Recursively create symlinks for all files and directories in $HOME/dotfiles/rex to point to $XDG_CONFIG_HOME/rex

# Configuration
DOTFILES_REX_DIR="$HOME/dotfiles/rex"
REX_CONFIG_DIR="$XDG_CONFIG_HOME/rex"

# Create fresh rex config directory
mkdir -p "$REX_CONFIG_DIR"

# Create symlinks for all files and directories
cd "$DOTFILES_REX_DIR" || exit
for item in $(find . -mindepth 1); do
  # Remove the leading ./
  item_path=${item#./}
  # Create parent directories if needed
  if [ -d "$DOTFILES_REX_DIR/$item_path" ]; then
    mkdir -p "$REX_CONFIG_DIR/$item_path"
  else
    mkdir -p "$(dirname "$REX_CONFIG_DIR/$item_path")"
    # Create symlink pointing to ~/dotfiles
    ln -sfv "$DOTFILES_REX_DIR/$item_path" "$REX_CONFIG_DIR/$item_path"
  fi
done

# Reload rex config so the server picks up the symlinked files
if command -v rex &>/dev/null; then
  echo "Reloading rex configuration..."
  rex config reload
else
  echo "rex not installed; skipping rex configuration reload."
fi
