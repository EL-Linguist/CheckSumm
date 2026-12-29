## CheckSumm v2.3.0

Initial public release of **CheckSumm** — a zero-dependency PowerShell 5.1 & Batch SHA-256 verification and release tracking utility for Windows.

### Highlights
- **Highlighted Core Actions:** Redesigned console UI with quick access to Repeat Last Check, Batch SHA-256 Verification, Favorite Release Tracker, and Folder Integrity Audits.
- **Multi-Favorite Builds & Release Downloader:** Track latest stable and beta releases across official repositories (GitHub & GTA Hub) with one-click download and automatic checksum verification.
- **Pre-Extraction Security Audit & Smart Unwrap:** Scans `.zip` contents for suspicious scripts before extraction, avoids redundant nested folders, and optionally moves verified archives to the Windows Recycle Bin.
- **Folder Integrity Manifests (`CheckSumm.manifest.json`):** Create SHA-256 snapshots of unpacked folders to detect modified or missing files.
- **Explorer Integration & Backups:** Desktop shortcut Drag-and-Drop, optional `.zip` right-click context menu entry, and one-click ZIP profile backup/restore.
- **Bilingual UI (EN/RU) & Themes:** English default preset (`CheckSumm.settings.default.json`) with full Russian translation and 4 console color themes.

### Installation
1. Download `CheckSumm-v2.3.0.zip` and verify its hash against `SHA256SUMS.txt`.
2. Extract all files into a folder and run `CheckSumm.bat`.
