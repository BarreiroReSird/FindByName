# LOGS

## 2026-12-04

- Batch variants now resolve the Desktop through the Windows known-folder registry value in both languages.
- Fixed Batch shortcut deduplication (`name(1).lnk`) and the fallback counter.
- Root launcher now checks the PowerShell version and falls back to Batch below 3.0.
- Clarified the literal wildcard behaviour (PowerShell only) and the minimum PowerShell version in `README.md`, `README.pt.md`, `CONTRIBUTING.md` and `DESIGN.md`.

## 2026-12-03

- Reworked the repository presentation: English-first `README.md`, full Portuguese `README.pt.md` and beginner guide `COMECE-AQUI.md`.
- Added banner and terminal demo SVGs, plus a 1280x640 social preview PNG, in `assets/`.
- Added `CONTRIBUTING.md`, `SECURITY.md`, `CHANGELOG.md` and `CODE_OF_CONDUCT.md`.
- Added issue and pull request templates, plus a CI workflow (PSScriptAnalyzer and batch CRLF check).
- Added `.editorconfig`.
- Updated `TASKS.md`, `README.txt` and `LEIAME.txt`.
- Removed all em/en dashes and replaced them with commas, colons or plain hyphens.
- Removed the remaining Portuguese gerunds from `LEIAME.txt`.

## 2026-11-24

- Rule: whenever the project is modified, always update all `.md` files and the `.git` state.

## 2026-11-24

- Updated `README.md` to reflect new folder structure (by language first, then type).

## 2026-11-24

- Reorganized scripts by language first, then by type: `ENG/Batch`, `ENG/PowerShell`, `PT/Batch`, `PT/PowerShell`.

## 2026-11-24

- Created `TASKS.md` and `LOGS.md` files.
