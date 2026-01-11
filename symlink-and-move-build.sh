#!/usr/bin/env bash
# Copyright © 2025 Imre Toth <tothimre@gmail.com> - Proprietary Software.

symlink-and-move-build() {
  local install_mode=false
  if [[ "$1" == "--install" ]]; then
    install_mode=true
  fi

  # 1. Verification: Ensure functions are loaded
  local required_funcs=(
    "symlink-and-move-generate-randomname"
    "symlink-and-move-list-home-mounts"
    "symlink-and-move-remove-home-mounts"
    "symlink-and-move"
  )

  # Functions that should have their own symlinks in /usr/local/bin
  local linkable_funcs=(
    "symlink-and-move-list-home-mounts"
    "symlink-and-move-remove-home-mounts"
  )

  for func in "${required_funcs[@]}"; do
    if ! declare -F "$func" > /dev/null; then
      echo "Error: Function '$func' is not loaded. Source your files first." >&2
      return 1
    fi
  done

  # 2. Build to a temporary file
  local tmp_file
  tmp_file=$(mktemp /tmp/symlink-and-move.XXXXXX)
  
  # Header
  {
    echo "#!/usr/bin/env bash"
    echo "# Auto-generated build on $(date)"
    echo "# Contains all dependencies. Multicall binary."
    echo ""
    echo "# --- Embedded Functions ---"
  } > "$tmp_file"

  # Dump definitions
  declare -f "${required_funcs[@]}" >> "$tmp_file"

  # Router Logic
  cat << 'EOF' >> "$tmp_file"

# --- Dynamic Router ---
CMD_NAME="$(basename "$0")"

# If called by a specific function name, run that function
if declare -F "$CMD_NAME" > /dev/null; then
    "$CMD_NAME" "$@"
else
    # Default fallback
    symlink-and-move "$@"
fi
EOF

  chmod +x "$tmp_file"

  # 3. Handle Output or Installation
  if [ "$install_mode" = true ]; then
    local dest_dir="/usr/local/bin"
    local main_exe="$dest_dir/symlink-and-move"

    echo "Installing to $dest_dir (requires sudo)..."
    
    # Move main executable
    echo "  -> Moving executable..."
    sudo mv "$tmp_file" "$main_exe"
    sudo chmod +x "$main_exe"

    # Create Symlinks
    for link_name in "${linkable_funcs[@]}"; do
      echo "  -> Linking $link_name"
      sudo ln -sf "$main_exe" "$dest_dir/$link_name"
    done

    echo "Installation complete. You can now run:"
    echo "  sudo symlink-and-move -m ..."
    echo "  symlink-and-move-list-home-mounts"
  else
    # Just output the temp file path
    echo "$tmp_file"
  fi
}
