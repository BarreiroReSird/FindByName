# LOGS

## 2026-12-12

- v1.0.1: all four variants now write `results.csv` inside the timestamped shortcuts folder, with quoted Name/Type/Path columns.
- PowerShell variants write the CSV as UTF-8 with BOM via `System.IO.File.WriteAllLines` so Excel reads accented names correctly; kept `New-Object` instead of `::new()` for PowerShell 3.0 compatibility.
- Batch variants build the CSV with quoted fields inside the existing results loop; verified that names containing commas stay valid.
- Updated `CHANGELOG.md` (new 1.0.1 section), `README.md`, `README.pt.md`, `README.txt`, `LEIAME.txt`, `COMECE-AQUI.md`, `DESIGN.md`, `TASKS.md` and this file.
- Added a gitignored `local/` folder for private notes, following the pattern used in other projects.

## 2026-12-04

- License switched from MIT to GPL-3.0; `LICENSE`, `README.md`, `README.pt.md` and `assets/banner.svg` updated.
- The `v1.0.0` tag was moved to the GPL commit so the release ships under GPL-3.0; earlier commits remain MIT.
- GitHub release v1.0.0 published with `FindByName-v1.0.0.zip` asset; repository description and topics set via API.
- `TASKS.md` updated: release and repo metadata tasks completed, registry search moved to studies.
- Git configured to use the GitHub noreply email for this repository.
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
