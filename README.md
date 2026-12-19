# WinAPT

## UNDER DEVELOPMENT

**WinAPT** is a Windows-native package manager inspired by Debian's Advanced Package Tool (APT). It brings a familiar Linux-style package management experience to Windows, allowing users to install, update, upgrade, and manage software through a command-line interface (CLI).

Unlike traditional package managers, WinAPT is primarily written in Windows Batch, meaning you don't need to install an additional package just to use this.

WinAPT is designed to provide a lightweight, straightforward, and familiar package management experience for Windows users.

## Features

- **APT-style Commands** — Manage software using familiar commands inspired by Debian APT.
- **Package Management** — Install, upgrade, update, and remove packages.
- **Package Repositories** — Retrieve package information and downloads from configured repositories.
- **Package Caching** — Cache downloaded packages to reduce unnecessary downloads.
- **Version Management** — Track installed package versions and identify available updates.
- **Automatic Updates** — Keep WinAPT itself up to date through its update mechanism.
- **Privilege Management** — Use the bundled `wsudo` utility for authenticated administrative operations.
- **Recovery Support** — Utilize bundled package management utilities to help recover interrupted operations.

## Bundled Components

WinAPT includes several utilities to support package management without requiring users to install them separately.

**7-Zip**

Used for package extraction and archive handling. It provides reliable extraction support for supported archive formats.

**WinRAR**

Provides additional archive compatibility, particularly for RAR archives. It can also serve as a fallback extraction utility when needed.

**DPKG**

A package management utility originating from Debian. WinAPT bundles DPKG to recover a interrupted package management tasks.

**wSudo**

A Windows privilege-management utility inspired by Linux's `sudo`.

It provides authenticated administrative execution, allowing WinAPT to perform operations that require elevated privileges without relying entirely on Windows.
WinAPT uses the name `wsudo` to avoid conflicts with Windows' built-in `sudo` command.

> **Note:** WinAPT currently targets Windows x64 systems. ARM-based Windows architectures are not supported.

## Installation

1. Visit the [WinAPT Releases](https://github.com/ghoz709playz559/WinAPT/releases) page.
2. Download the latest available installer.
3. Run the installer and follow the installation instructions.
4. Open Command Prompt or Windows Terminal.
5. Start using WinAPT through the `apt` command.

## Usage

WinAPT provides an APT-inspired command-line interface.

Basic command structure:

```bat
apt <command> [arguments]
```

Common operations include:

| Command                 | Description                                       |
| ----------------------- | ------------------------------------------------- |
| `apt update`            | Refresh package repository information.           |
| `apt upgrade`           | Upgrade WinAPT.                                   |
| `apt install <package>` | Install a package.                                |
| `apt remove <package>`  | Remove an installed package.                      |
| `apt autoremove`        | Remove unnecessary packages.                      |
| `apt clean`             | Clean cached package files.                       |
| `apt --help`            | Display available commands and usage information. |

*Note: New Commands will be released soon!*

## Package Repositories

WinAPT uses remote package repositories to retrieve package information, versions, and downloadable package files.

Packages are retrieved from configured repository sources and processed by WinAPT's package management system.

## Package Management

WinAPT manages package installations through its package database, version information, and local cache.

Its package management workflow is designed to:

1. Retrieve package metadata.
2. Check package versions and dependencies where supported.
3. Download the required package files.
4. Extract and process package contents.
5. Record installed package information.
6. Maintain package state for future upgrades and removals.

WinAPT also includes recovery-related functionality to help handle interrupted package operations.

## Authentication and Privileges

Some package operations require administrator privileges.

WinAPT includes `wsudo`, which provides an authenticated execution workflow for administrative commands.

Its authentication system supports:

- Password-based authentication.
- Authentication caching.
- Configurable authentication timeouts.
- Authentication cache management.

This allows privileged operations to be handled through a dedicated WinAPT utility.

## Updating WinAPT

WinAPT includes an update mechanism that allows users to retrieve newer versions of the package manager.

The update process is designed to retrieve release files and update the existing installation without requiring users to manually reinstall WinAPT for every release.

For available versions, visit the [Releases page](https://github.com/ghoz709playz559/WinAPT/releases).

## FAQ

### Q: Is WinAPT the same as Debian APT?

No. WinAPT is inspired by Debian's APT but is independently developed for Windows.

It aims to provide a familiar package management experience while adapting its functionality to Windows' filesystem, command-line environment, and software distribution model.

### Q: Do I need Linux or WSL to use WinAPT?

No. WinAPT is designed to run natively on Windows.

Its core functionality is implemented using Windows Batch and bundled utilities.

### Q: Does WinAPT require additional dependencies?

WinAPT bundles several utilities required for its package management functionality, including 7-Zip, WinRAR, DPKG, and `wsudo`.

You do not need to install these utilities separately when using the bundled distribution.

### Q: Does WinAPT support Windows ARM?

Currently, no. WinAPT targets x64 Windows systems and does not officially support ARM-based architectures.

### Q: Why does WinAPT include DPKG?

DPKG provides package-related functionality originating from Debian. WinAPT bundles it to assist with package processing and recovery-related tasks.

### Q: Why does WinAPT use wsudo instead of sudo?

Windows already includes a `sudo` command on supported versions. WinAPT uses `wsudo` to avoid naming conflicts and provide its own authentication and privilege-management workflow.

### Q: Where can I download WinAPT?

You can download the latest available release from the official [GitHub Releases](https://github.com/ghoz709playz559/WinAPT/releases) page.

### Q: Where can I find packages?

Visit the official [WinAPT Packages Repository](https://github.com/ghoz709playz559/packages).

### Q: Where can I report bugs or request features?

Please use the GitHub issue tracker:

- [Report a Bug](https://github.com/ghoz709playz559/WinAPT/issues)
- [Request a Feature](https://github.com/ghoz709playz559/WinAPT/issues)
- [View Discussions](https://github.com/ghoz709playz559/WinAPT/discussions)

When reporting a bug, include the WinAPT version, the command you executed, and the error output whenever possible.

## Contributing

Contributions to WinAPT are welcome!

If you want to improve WinAPT, fix bugs, or introduce new functionality, you can contribute through GitHub.

1. Fork the repository.
2. Create a new branch for your changes.
3. Implement and test your changes.
4. Submit a Pull Request.

Please ensure your changes are compatible with WinAPT's supported Windows environments.

## License

WinAPT is distributed under the [MIT License](https://github.com/ghoz709playz559/WinAPT/blob/dev/LICENSE).

See the LICENSE file for additional information.

## Star History

If you find WinAPT useful, consider giving the project a star on GitHub!

Your support helps the project grow and encourages further development.
