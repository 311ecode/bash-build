#!/usr/bin/env bash
testMixedAliasDelimiters() {
    echo "🧪 Testing Alias Mapping (internal:exposed logic)"
    
    local test_bin_dir=$(mktemp -d)
    local name="mapping-tool"
    local sources="addPath toClip"
    # Logic: addPath stays internal, addPath2 is exposed. 
    #        toClip stays internal, toClip2 is exposed.
    local aliases="addPath:addPath2 toClip:toClip2"

    # Mock functions in RAM for the builder to find
    addPath() { echo "adding path"; }
    toClip() { echo "copying to clip"; }

    # Run installation
    bash-build-install "$name" "$sources" "$aliases" "$test_bin_dir" --install

    local success=true

    # 1. Verify EXPOSED names exist
    for exposed in "addPath2" "toClip2"; do
      if [[ -L "$test_bin_dir/$exposed" ]]; then
        echo "✅ SUCCESS: Exposed link '$exposed' created"
      else
        echo "❌ ERROR: Exposed link '$exposed' missing"
        success=false
      fi
    done

    # 2. Verify INTERNAL names were NOT created as files/links
    for internal in "addPath" "toClip"; do
      if [[ -e "$test_bin_dir/$internal" ]]; then
        echo "❌ ERROR: Internal name '$internal' should NOT exist on disk"
        success=false
      else
        echo "✅ SUCCESS: Internal name '$internal' correctly ignored"
      fi
    done

    # 3. Verify total link count (should be exactly 2)
    local link_count=$(find "$test_bin_dir" -type l | wc -l)
    if [[ "$link_count" -eq 2 ]]; then
      echo "✅ SUCCESS: Correct total symlink count (2)"
    else
      echo "❌ ERROR: Expected 2 symlinks, found $link_count"
      success=false
    fi

    rm -rf "$test_bin_dir"
    [[ "$success" == true ]] && return 0 || return 1
}
