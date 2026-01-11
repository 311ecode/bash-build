#!/usr/bin/env bash
# Copyright © 2025 Imre Toth <tothimre@gmail.com> - Proprietary Software.
# Description: Removes symlink-and-move and associated links from /usr/local/bin.

uninstall-symlink-and-move() {
  local install_dir="/usr/local/bin"
  
  # List of potential files/links to remove
  local targets=(
    "symlink-and-move"
    "symlink-and-move-list-home-mounts"
    "symlink-and-move-remove-home-mounts"
    "symlink-and-move-generate-randomname"
  )

  echo "Uninstalling symlink-and-move from $install_dir..."
  echo "You may be prompted for your sudo password."

  for target in "${targets[@]}"; do
    local file_path="$install_dir/$target"
    
    # Check if file or symlink exists
    if [[ -f "$file_path" || -L "$file_path" ]]; then
      echo "Removing: $file_path"
      if sudo rm "$file_path"; then
        echo "  - Deleted."
      else
        echo "  - Error: Failed to delete." >&2
      fi
    else
      # verbose check: echo "Skipping: $target (not found)"
      : 
    fi
  done

  echo "Uninstallation complete."
}

# Execute immediately if run as a script
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    uninstall-symlink-and-move
fi
