# symlink-and-move Tool Suite

A multicall binary system for managing file operations with symlink creation and mount point management.

## Parameters

### Main Command: `symlink-and-move`
The primary function that handles file operations with symlink creation.

**Usage:**
```bash
symlink-and-move [options]
```

**Note:** Specific parameters for `symlink-and-move` are not defined in the provided build/uninstall scripts. Refer to the actual implementation of the `symlink-and-move` function for detailed parameter information.

### Helper Commands:

#### `symlink-and-move-list-home-mounts`
Lists home directory mount points.

**Usage:**
```bash
symlink-and-move-list-home-mounts
```

**Parameters:** None - this is a standalone utility function.

#### `symlink-and-move-remove-home-mounts`
Removes home directory mount points.

**Usage:**
```bash
symlink-and-move-remove-home-mounts
```

**Parameters:** None - this is a standalone utility function.

#### `symlink-and-move-generate-randomname`
Generates random names (used internally by the main function).

**Note:** This function is embedded in the multicall binary but does not have a direct command-line interface.

## Installation

### Building and Installing
1. Ensure all required functions are loaded in your shell session
2. Run the build function with installation flag:

```bash
symlink-and-move-build --install
```

This will:
- Create a multicall binary at `/usr/local/bin/symlink-and-move`
- Create symlinks for helper commands
- Require sudo privileges for installation

### Building Only (Development)
To build without installing (outputs temporary file path):
```bash
symlink-and-move-build
```

## Usage Examples

### Basic Usage
```bash
# Use the main function (exact parameters depend on implementation)
sudo symlink-and-move -m [arguments]

# List home mounts
symlink-and-move-list-home-mounts

# Remove home mounts
symlink-and-move-remove-home-mounts
```

### Installation Example
```bash
# Source your function definitions first
source your-functions-file.sh

# Install the tool suite
symlink-and-move-build --install
```

## Uninstallation

To completely remove the tool suite:
```bash
# Run the uninstall script
uninstall-symlink-and-move
```

Or execute the uninstall function directly if loaded:
```bash
uninstall-symlink-and-move
```

This removes:
- `/usr/local/bin/symlink-and-move` (main binary)
- `/usr/local/bin/symlink-and-move-list-home-mounts` (symlink)
- `/usr/local/bin/symlink-and-move-remove-home-mounts` (symlink)
- `/usr/local/bin/symlink-and-move-generate-randomname` (if exists)

## Technical Details

### Multicall Binary Architecture
The system uses a multicall binary pattern where:
- A single executable (`symlink-and-move`) contains all functions
- Symlinks point to the main binary with different names
- The binary detects which function to run based on `$(basename "$0")`
- Default fallback is the main `symlink-and-move` function

### Required Functions for Building
The build process requires these functions to be loaded:
- `symlink-and-move-generate-randomname`
- `symlink-and-move-list-home-mounts`
- `symlink-and-move-remove-home-mounts`
- `symlink-and-move` (main function)

### File Structure After Installation
```
/usr/local/bin/
├── symlink-and-move                    # Main multicall binary
├── symlink-and-move-list-home-mounts   # Symlink to main binary
└── symlink-and-move-remove-home-mounts # Symlink to main binary
```

## Dependencies

- Bash shell
- Sudo privileges for installation
- All required functions must be sourced before building

## Notes

- The tool is designed for systems with `/usr/local/bin` in PATH
- Installation requires appropriate permissions
- The uninstall script removes all associated files and symlinks
- Each symlinked command runs the corresponding embedded function

## Copyright
© 2025 Imre Toth <tothimre@gmail.com> - Proprietary Software.
