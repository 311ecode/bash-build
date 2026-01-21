bash-build-install() {
  local main_cmd="$1"
  local sources_str="$2"
  local aliases_str="$3"
  local install_dir="${4:-/usr/local/bin}" # Default path
  
  # Parse flags (starting from 5th arg)
  local install_mode=false
  local cmd_prefix=""
  local arg
  
  # Shift past mandatory args to process flags
  shift 4 2>/dev/null || true

  for arg in "$@"; do
    case "$arg" in
      --install) install_mode=true ;;
      --sudo)    cmd_prefix="sudo" ;;
      *)
        # If user passed a specific path as a non-flag arg later (rare but handled)
        if [[ ! "$arg" =~ ^-- ]]; then
           install_dir="$arg"
        fi
        ;;
    esac
  done

  # --- Internal Variables ---
  local sources
  local aliases
  local func
  local tmp_file
  local link_name
  local dest_exe

  # Split strings into arrays
  IFS=' ' read -r -a sources <<< "$sources_str"
  IFS=' ' read -r -a aliases <<< "$aliases_str"

  # 1. Verification: Ensure functions are loaded in RAM
  for func in "${sources[@]}"; do
    if ! declare -F "$func" > /dev/null; then
      echo "Error: Function '$func' is not loaded in the current environment." >&2
      return 1
    fi
  done

  # 2. Build Artifact
  tmp_file=$(mktemp "/tmp/${main_cmd}.XXXXXX")
  
  # Header
  {
    echo "#!/usr/bin/env bash"
    echo "# Auto-generated build on $(date)"
    echo "# Multicall binary for: ${main_cmd}"
    echo ""
    echo "# --- Embedded Functions ---"
  } > "$tmp_file"

  # Dump definitions from RAM
  declare -f "${sources[@]}" >> "$tmp_file"

  # Dynamic Router Logic
  cat << EOF >> "$tmp_file"

# --- Dynamic Router ---
CMD_NAME="\$(basename "\$0")"

# If called by a specific function name, run that function
if declare -F "\$CMD_NAME" > /dev/null; then
  "\$CMD_NAME" "\$@"
else
  # Default fallback
  ${main_cmd} "\$@"
fi
EOF

  chmod +x "$tmp_file"

  # 3. Output or Install
  if [ "$install_mode" = true ]; then
    dest_exe="${install_dir}/${main_cmd}"
    echo "Installing ${main_cmd} to ${install_dir}..."

    $cmd_prefix mv "$tmp_file" "$dest_exe"
    $cmd_prefix chmod +x "$dest_exe"

    for link_name in "${aliases[@]}"; do
      echo "  -> Linking $link_name"
      $cmd_prefix ln -sf "$dest_exe" "${install_dir}/${link_name}"
    done
    echo "Installation complete."
  else
    echo "$tmp_file"
  fi
}