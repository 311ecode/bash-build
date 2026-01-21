#!/usr/bin/env bash
testSymlinkAndMoveSuite() {
  export LC_NUMERIC=C  # 🔢 Ensures consistent number/locale formatting

  # --- Mock Setup ---
  # We define dummy versions of the required functions so the builder can find them in RAM
  just-test-generate-randomname() { echo "random_name"; }
  just-test-list-home-mounts() { echo "listing mounts"; }
  just-test-remove-home-mounts() { echo "removing mounts"; }
  just-test() { echo "main command executed"; }

  # --- Test Registry ---
  local test_functions=(
    "testGenericBuilderDryRun"
    "testInstallationLogic"
    "testUninstallationLogic"
    "testWrapperExecution"
  )

  local ignored_tests=()

  # Execute the runner 🚀
  bashTestRunner test_functions ignored_tests
  return $?
}