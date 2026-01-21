bash-build-install() {
  local main_cmd="$1"
  local sources_str="$2"
  local aliases_str="$3"
  local install_dir="${4:-/usr/local/bin}"
  
  install_dir="${install_dir/#\~/$HOME}"
  local install_mode=false
  local cmd_prefix=""
  shift 4 2>/dev/null || true

  for arg in "$@"; do
    [[ "$arg" == "--install" ]] && install_mode=true
    [[ "$arg" == "--sudo" ]] && cmd_prefix="sudo"
  done

  # 1. Parse Sources (Space or Colon allowed as delimiters here)
  local sources
  IFS=' [:]' read -r -a sources <<< "$sources_str"

  # 2. Verification
  for func in "${sources[@]}"; do
    if ! declare -F "$func" > /dev/null; then
      echo "Error: Function '$func' not found in RAM." >&2
      return 1
    fi
  done

  # 3. Build Artifact
  local tmp_file=$(mktemp "/tmp/${main_cmd}.XXXXXX")
  {
    echo "#!/usr/bin/env bash"
    declare -f "${sources[@]}"
    cat << 'EOF'
CMD_NAME="$(basename "$0")"
# Dynamic Routing
if declare -F "$CMD_NAME" > /dev/null; then
  "$CMD_NAME" "$@"
else
EOF
    echo "  ${sources[0]} \"\$@\""
    echo "fi"
  } > "$tmp_file"
  chmod +x "$tmp_file"

  # 4. Installation with Mapping Logic
  if [ "$install_mode" = true ]; then
    mkdir -p "$install_dir"
    local dest_exe="${install_dir}/${main_cmd}"
    $cmd_prefix mv "$tmp_file" "$dest_exe"
    $cmd_prefix chmod +x "$dest_exe"

    # Split aliases by SPACE only first to preserve the colons for mapping
    local alias_entries
    IFS=' ' read -r -a alias_entries <<< "$aliases_str"

    for entry in "${alias_entries[@]}"; do
      local link_name
      if [[ "$entry" == *":"* ]]; then
        # Mapping mode: use part after colon
        link_name="${entry#*:}"
      else
        # Standard mode: use the whole string
        link_name="$entry"
      fi

      if [[ "$link_name" != "$main_cmd" ]]; then
        echo "  -> Linking: $link_name"
        $cmd_prefix ln -sf "$main_cmd" "${install_dir}/${link_name}"
      fi
    done
    echo "Installation complete."
  else
    echo "$tmp_file"
  fi
}
