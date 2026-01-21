#!/usr/bin/env bash
testInstallationLogic() {
    echo "🧪 Testing installation logic (to temporary directory)"
    
    local test_bin_dir=$(mktemp -d)
    local name="just-test-test"
    local sources="just-test just-test-list-home-mounts"
    local aliases="just-test-list-home-mounts"

    # Run installation (no sudo for this test to avoid password prompt in CI)
    bash-build-install "$name" "$sources" "$aliases" "$test_bin_dir" --install

    # 1. Check main binary
    if [[ -x "$test_bin_dir/$name" ]]; then
      echo "✅ SUCCESS: Main binary installed"
    else
      echo "❌ ERROR: Main binary not found in $test_bin_dir"
      return 1
    fi

    # 2. Check symlink
    if [[ -L "$test_bin_dir/just-test-list-home-mounts" ]]; then
      echo "✅ SUCCESS: Symlink created"
    else
      echo "❌ ERROR: Symlink missing"
      return 1
    fi

    # Clean up
    rm -rf "$test_bin_dir"
    return 0
  }