#!/usr/bin/env bash
testUninstallationLogic() {
    echo "🧪 Testing uninstallation logic"
    
    local test_bin_dir=$(mktemp -d)
    local name="uninstall-me"
    local alias="alias-me"
    
    touch "$test_bin_dir/$name"
    ln -s "$test_bin_dir/$name" "$test_bin_dir/$alias"

    echo "🔄 Running uninstaller..."
    bash-build-uninstall "$name" "$alias" "$test_bin_dir"

    if [[ ! -f "$test_bin_dir/$name" && ! -L "$test_bin_dir/$alias" ]]; then
      echo "✅ SUCCESS: All files removed"
      rm -rf "$test_bin_dir"
      return 0
    else
      echo "❌ ERROR: Files still remain after uninstallation"
      rm -rf "$test_bin_dir"
      return 1
    fi
  }