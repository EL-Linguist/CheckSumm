<div align="center">

# 🛡️ C H E C K S U M M

### Native PowerShell 5.1 SHA-256 Archive & Release Verifier for Windows

![Version](https://img.shields.io/badge/Version-2.4.1-blue)
![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE?logo=powershell&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11-0078D4?logo=windows&logoColor=white)
![Dependencies](https://img.shields.io/badge/Dependencies-Zero-brightgreen)
![Language](https://img.shields.io/badge/Lang-EN%20%7C%20RU-purple)
[![Wiki](https://img.shields.io/badge/Docs-Wiki-informational?logo=github)](../../wiki/Home)

**Verify archives before extraction · Audit ZIP contents · Track releases · Keep extracted folders verifiable**

[Getting Started](#-getting-started) ·
[Key Features](#-key-features) ·
[Plugin API](#-user-plugins) ·
[Wiki](../../wiki/Home)

</div>

---

## 📚 Wiki

| Guide | Description |
|---|---|
| [Wiki Home](../../wiki/Home) | Project overview and documentation index |
| [Commands & Menus](../../wiki/Commands-and-Menus) | Menu options, commands, and workflows |
| [Settings & Config](../../wiki/Settings-and-Configuration) | Configuration and preferences |
| [Plugin API](../../wiki/Plugin-Development-Guide) | Plugin development guide |
| [Plugin Recipes](../../wiki/Plugin-Recipes) | Practical plugin examples |
| [Architecture & Security](../../wiki/Architecture-and-Security) | Modules, verification, and security design |
| [Troubleshooting & FAQ](../../wiki/Troubleshooting-and-FAQ) | Common issues and answers |

## ✨ Key Features

| Feature | Description |
|---|---|
| 🔐 **SHA-256 Verification** | Automatically looks for checksum data in `SHA256SUMS`, `SHA256SUMS(1).txt`, `*.sha256`, `*.sum`, `checksums.txt`, and `manifest.txt`. Can also use the clipboard or a URL, and recognizes browser duplicate downloads such as `archive(1).zip`. |
| 🛡️ **Pre-Extract Security Audit** | Inspects ZIP contents before extraction and flags potentially risky script types such as `.vbs`, `.ps1`, `.bat`, `.cmd`, and `.scr`, as well as suspicious double extensions. |
| 📦 **Smart Unwrap & Cleanup** | Removes an unnecessary single top-level folder during extraction and can move a verified ZIP archive to the Windows Recycle Bin. |
| 📥 **Fresh `[11]` & Watch `[12]` Modes** | Fresh mode quickly checks recently downloaded archives. Watch mode waits for browser downloads such as `.crdownload` and `.part` to finish, then verifies them. |
| 📡 **Live Release Tracker & Self-Update** | Tracks releases on GitHub and Forgejo/GTA Hub for Tequila, VODKA Continued, VODKA, and LarpMoreBetter. Includes a built-in CheckSumm self-update profile. |
| 🧰 **Editable Presets** | Edit or delete any build profile, including built-in presets, and restore the default built-in profiles in one click. |
| 🧩 **User Plugins** | Automatically loads `Plugins\*.ps1` files. Plugins can register commands through `Register-CheckSummPlugin` and appear in the `[13] Plugins` menu. |
| 🎨 **3 UI Styles & Full Lite Mode** | Choose Classic, Compact, or Minimal styles in Settings `[18]`. Full Lite Mode provides a quieter workflow with fewer pauses and prompts. |
| 🗂️ **Folder Integrity Manifests** | Create and verify `CheckSumm.manifest.json` files to detect missing or changed files in extracted folders. |
| 🖱️ **Explorer Context Menu & Drag-and-Drop** | Pass files to CheckSumm by dragging them onto the launcher. Optionally add a CheckSumm verification action to the Windows Explorer context menu. |

## 🏗️ Modular Architecture

CheckSumm uses built-in Windows PowerShell 5.1 and .NET APIs; it does not require external binaries, Python, or Node.js. The repository is organized into focused modules:

```text
CHECKSUMM/
├── CheckSumm.bat                      # Launcher; supports drag-and-drop
├── CheckSumm.ps1                      # Main controller, menus, and workflows
├── CheckSumm.Core.ps1                 # Hashing, release checks, manifests, and core functions
├── CheckSumm.Locale.ps1               # English/Russian strings and UI rendering
├── CheckSumm.Extras.ps1                # Additional workflows, UI styles, and helpers
├── CheckSumm.builds.json               # Build profiles and presets
├── CheckSumm.settings.default.json     # Default settings
├── Plugins/
│   └── Sample.DiskInfo.ps1             # Example user plugin
└── README.md
```

## 🚀 Getting Started

1. Download the **CheckSumm v2.4.1** release ZIP from the repository’s [Releases](../../releases) page.
2. Extract the archive to a folder of your choice.
3. Run `CheckSumm.bat`.
4. Use the interactive menu to verify an archive, inspect a file, or select another workflow.

CheckSumm supports OneDrive and paths containing non-ASCII characters, including Cyrillic. Optional settings include UI style, automatic extraction, moving verified archives to the Recycle Bin, a desktop shortcut, and the Explorer context menu.

### 🔍 Single File Hash Inspector `[5]`

Use **Single File Hash Inspector** to check a standalone file—such as an `.exe`, `.dll`, or `.zip`—without selecting a build profile. Provide a file path or drag the file into the terminal. The inspector displays MD5, SHA-1, and SHA-256 hashes, can compare the result with a hash in the clipboard, and can copy the SHA-256 value back to the clipboard.

## 🧩 User Plugins

Place plugin scripts in the `Plugins\` folder. CheckSumm loads `*.ps1` plugin files automatically. A plugin can register a menu item with `Register-CheckSummPlugin`.

Minimal example:

```powershell
Register-CheckSummPlugin `
    -Name "Example: Show a message" `
    -Action {
        Write-Host "Hello from a CheckSumm plugin!"
        Read-Host "Press Enter to return to the menu" | Out-Null
    }
```

See the [Plugin Development Guide](../../wiki/Plugin-Development-Guide) and [Plugin Recipes](../../wiki/Plugin-Recipes) for the available API and more examples.

## 📜 Version History

- **`v2.4.1`** — Adds editing and deletion for built-in and custom build profiles, one-click restoration of default built-in profiles, and the CheckSumm self-update profile.
- **`v2.4.0`** — Adds the modular `CheckSumm.Extras.ps1` component, Classic/Compact/Minimal UI styles, Full Lite Mode, Fresh `[11]` and Watch `[12]` workflows, and broader checksum auto-detection.
- **`v2.3.1`** — Adds the Single File Hash Inspector, drag-and-drop path handling, and OneDrive/UTF-8 improvements.
- **`v2.3.0`** — Adds the Core Actions dashboard, multi-favorite release downloads, folder integrity manifests, the Explorer context menu, and ZIP profile backups.

<div align="center">

---

**Built with native PowerShell 5.1 · Designed for Windows · Zero external dependencies**

[Wiki](../../wiki/Home) · [Releases](../../releases) · [Report an Issue](../../issues)

</div>
