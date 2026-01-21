#!/usr/bin/env bash
testGenericBuilderDryRun() {
    echo "🧪 Testing generic builder dry-run (no install)"
    
    local name="test-tool"
    local sources="just-test"
    local aliases="test-alias"
    
    # Run builder without --install
    local tmp_file
    tmp_file=$(bash-build-install "$name" "$sources" "$aliases" "/tmp/bin")

    if [[ -f "$tmp_file" ]]; then
      echo "✅ SUCCESS: Temporary build file created at $tmp_file"
      
      # Check if the function was actually dumped into the file
      if grep -q "just-test ()" "$tmp_file"; then
        echo "✅ SUCCESS: Function definition found in artifact"
      else
        echo "❌ ERROR: Function definition missing from artifact"
        return 1
      fi
      
      rm -f "$tmp_file"
      return 0
    else
      echo "❌ ERROR: No temporary file returned by builder"
      return 1
    fi
  }