bash-build-uninstall() {
  local main_cmd="$1"
  local aliases_str="$2"
  local install_dir="${3:-/usr/local/bin}"
  local cmd_prefix=""
  local arg

  shift 3 2>/dev/null || true
  for arg in "$@"; do
    if [[ "$arg" == "--sudo" ]]; then
      cmd_prefix="sudo"
    fi
  done

  local aliases
  IFS=' ' read -r -a aliases <<< "$aliases_str"
  
  # Combine main command and aliases
  local targets=("${main_cmd}" "${aliases[@]}")
  local target
  local file_path

  echo "Uninstalling ${main_cmd} from ${install_dir}..."

  for target in "${targets[@]}"; do
    file_path="${install_dir}/${target}"
    
    if [[ -f "$file_path" || -L "$file_path" ]]; then
      echo "Removing: $file_path"
      if $cmd_prefix rm "$file_path"; then
        echo "  - Deleted."
      else
        echo "  - Error: Failed to delete." >&2
      fi
    fi
  done
  echo "Uninstallation complete."
}