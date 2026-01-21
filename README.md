# Bash Function Build & Install System

A minimalist toolkit designed to transform live Bash functions into portable, standalone "multicall" binaries. This system allows you to package functions currently loaded in your RAM into a single executable file that can be distributed or installed system-wide.

## 🚀 Overview

The system consists of two primary engines:
* **`bash-build-install`**: The builder engine. It extracts function definitions from the environment, wraps them in a dynamic router, and generates a bash script artifact.
* **`bash-build-uninstall`**: The cleanup engine. It removes the generated binaries and any associated symlinks from the installation directory.

## 🛠 How it Works

The builder uses a "Multicall" architecture. A single script contains multiple function definitions and a router that checks `basename $0`. 

1.  **Dumping**: It uses `declare -f` to pull the source code of functions directly from the active shell session.
2.  **Routing**: It injects a router logic at the bottom of the file.
3.  **Linking**: If installed, it creates symlinks for secondary functions pointing back to the main binary. When you run a symlink, the script identifies which function to execute based on the name used to call it.



## 📋 Usage

### Building and Installing
To package functions into a binary, ensure the functions are sourced in your current shell, then run:

```bash
bash-build-install "main-cmd" "source_func1 source_func2" "alias1 alias2" "/usr/local/bin" --install --sudo

```

### Parameters

| Parameter | Description |
| --- | --- |
| `main_cmd` | The name of the primary executable file. |
| `sources_str` | Space-separated list of function names to include in the build. |
| `aliases_str` | Space-separated list of names that should act as symlinks to the main command. |
| `install_dir` | The target directory (default: `/usr/local/bin`). |
| `--install` | Flag to move the artifact to the install directory. |
| `--sudo` | Use sudo for move and link operations. |

### Uninstalling

To remove the installed tools:

```bash
bash-build-uninstall "main-cmd" "alias1 alias2" "/usr/local/bin" --sudo

```

## 🧪 Testing

The project includes a comprehensive test suite located in the `test/` directory, covering:

* Dry-run artifact generation.
* Installation logic and file permission handling.
* Uninstallation and cleanup verification.
* Tool-specific wrapper execution.

---

© 2025-2026 Imre Toth
