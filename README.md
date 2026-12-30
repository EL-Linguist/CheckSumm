<div align="center">

# 🛡️ C H E C K S U M M

**Native PowerShell 5.1 SHA-256 Archive & Release Verifier for Windows**

[![Version](https://shields.io)](../../releases)
[![PowerShell](https://shields.io)](https://microsoft.com)
[![Platform](https://shields.io)]()
[![Zero Dependencies](https://shields.io)]()
[![Localization](https://shields.io)]()

*Verify archives before extraction • Audit ZIP payloads • Track official releases • Automate your workflow*

</div>

---

## ✨ Key Features

| Feature | Description |
| :--- | :--- |
| **🔐 SHA-256 Verification** | Fast native hashing with universal auto-detection (`SHA256SUMS`, `SHA256SUMS(1).txt`, `*.sha256`, `*.sum`, `checksums.txt`, `manifest.txt`, Clipboard & direct URLs). |
| **🛡️ Pre-Extract Security Audit** | Scans `.zip` contents *before* extraction to flag suspicious scripts (`.vbs`, `.ps1`, `.bat`, `.cmd`, `.scr`, double extensions). |
| **📦 Smart Unwrap & Cleanup** | Automatically strips redundant single root folders during extraction and safely moves verified `.zip` archives to the Windows Recycle Bin. |
| **📥 Fresh & Watch Modes** | **`[11]` Fresh Check** picks up recently downloaded archives in 1 click; **`[12]` Watch Mode** waits for browser downloads (`.crdownload`/`.part`) to finish and verifies automatically. |
| **📡 Live Release Tracker** | Fetches latest releases & checksums directly from **GitHub** and **Forgejo / GTA Hub** for your starred builds (`Tequila`, `VODKA Continued`, `VODKA`, `LarpMoreBetter`, or custom). |
| **🎨 3 UI Styles & Lite Mode** | Switch between **`Classic`**, **`Compact`**, and **`Minimal`** designs + 4 color themes, or enable **Full Lite Mode** for zero-click verification. |
| **🗂️ Folder Integrity Manifests** | Generates `CheckSumm.manifest.json` snapshots to detect modified or missing files inside unpacked folders anytime. |
| **🖱️ Explorer & Drag-and-Drop** | Drag `.zip` + checksum files onto `CheckSumm.bat` / Desktop shortcut, or add **`CheckSumm: Verify SHA-256`** to Windows `.zip` right-click context menu. |

---

## 🏗️ Modular Architecture

CheckSumm requires **zero external binaries or Python/Node runtimes**—it runs purely on built-in Windows PowerShell 5.1 and .NET APIs:

```text
CHECKSUMM/
├── CheckSumm.bat                  # UTF-8 entry launcher (supports Drag & Drop)
├── CheckSumm.ps1                  # Main controller, interactive menus & workflows
├── CheckSumm.Core.ps1             # SHA-256 engine, release scrapers, manifests & Recycle Bin API
├── CheckSumm.Locale.ps1           # Bilingual EN/RU dictionary, color themes & box renderers
├── CheckSumm.Extras.ps1           # Modular plugin: UI styles, Lite mode, Watch & universal resolver
└── CheckSumm.settings.default.json# Clean default configuration profile
```

---

## 🚀 Getting Started

1. **Download** the latest `CheckSumm-v2.4.0.zip` from the [**Releases**](../../releases) page.
2. **Extract** the archive into any folder (fully supports **OneDrive** and **non-ASCII / Cyrillic** paths).
3. **Launch** `CheckSumm.bat`.
4. *(Optional)* Open **Settings `[7]`** to:
   - Switch between **`Classic` / `Compact` / `Minimal`** UI styles (`[18]`)
   - Enable **Auto-Extract** (`[5]`) & **Move to Recycle Bin** (`[6]`)
   - Create a **Desktop Shortcut** (`[13]`) or install the **Windows `.zip` Context Menu** (`[14]`)

---

## 🔍 Single File Hash Inspector (`[5]`)

Need to check a standalone `.exe`, `.dll`, or `.zip` without a build profile?
Open **`[5] Single File Hash Inspector`**, drag any file into the terminal window, and instantly get:
- **MD5**, **SHA-1**, and **SHA-256** checksums
- Automatic comparison against any 64-character hash currently stored in your **Clipboard**
- One-key copy (`Y`) of the resulting SHA-256 back to Clipboard

---

## 📜 Version History (Highlights)

- **`v2.4.0`** — Modular `CheckSumm.Extras.ps1` plugin, `Classic`/`Compact`/`Minimal` UI styles, Full Lite Mode, Fresh `[11]` & Watch `[12]` modes, universal launcher checksum auto-detection.
- **`v2.3.1`** — Single File Hash Inspector, Drag-and-Drop path sanitizer, OneDrive UTF-8 fixes.
- **`v2.3.0`** — Core Actions dashboard, multi-favorite release downloader, `CheckSumm.manifest.json` folder auditor, Explorer context menu & ZIP profile backups.

---

<div align="center">
<sub>Built with native PowerShell 5.1 • Designed for speed, safety, and zero-friction verification</sub>
</div>
