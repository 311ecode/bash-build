#!/usr/bin/env bash
testSymlinkAndMoveSuite() {
  export LC_NUMERIC=C

  # --- Mock Setup ---
  my-test-func() { echo "executing function"; }

  # --- Test Registry ---
  local test_functions=(
    "testGenericBuilderDryRun"
    "testInstallationLogic"
    "testUninstallationLogic"
    "testMixedAliasDelimiters"
  )

  local ignored_tests=()

  # Execute the runner
  bashTestRunner test_functions ignored_tests
  return $?
}
