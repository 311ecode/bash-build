#!/usr/bin/env bash
testWrapperExecution() {
    echo "🧪 Testing tool-specific wrapper function"
    
    # --- Local Mock Setup for this specific test ---
    # We define the build wrapper specifically for the test context
    just-test-build() {
        local name="just-test"
        local sources="just-test just-test-generate-randomname"
        local aliases="just-test-generate-randomname"
        local default_path="/tmp/bin"

        # Call the generic engine
        bash-build-install "$name" "$sources" "$aliases" "$default_path" "$@"
    }

    # Ensure dependencies for the build are in RAM for declare -f to work
    just-test-generate-randomname() { echo "random"; }
    just-test() { echo "main"; }

    # We test if the wrapper correctly calls the builder by checking its output
    local result
    result=$(just-test-build)

    # Check if the result is a path to a temporary file in /tmp
    if [[ "$result" == /tmp/just-test.* ]]; then
      echo "✅ SUCCESS: Wrapper successfully triggered generic builder"
      rm -f "$result"
      return 0
    else
      echo "❌ ERROR: Wrapper output unexpected: $result"
      return 1
    fi
}
