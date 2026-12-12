# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.1] - 2026-12-12

### Added

- All variants now export the full results list to `results.csv` inside the timestamped shortcuts folder, with quoted `Name`, `Type` and `Path` columns. The PowerShell variant writes UTF-8 with BOM so Excel reads accented names correctly.

### Changed

- Clarified that literal handling of `*`, `?`, `[` and `]` applies only to the PowerShell variant, and that PowerShell 3.0+ is the minimum.

### Fixed

- Batch variants now resolve the real Desktop folder instead of a hardcoded localized name.
- Fixed duplicate shortcut numbering in the Batch variants (`name(1).lnk` instead of skipping to `name(2).lnk`).
- Fixed the Batch shortcut fallback counter, which reset on every item.
- Root launcher now falls back to Batch when PowerShell is missing or older than 3.0.

## [1.0.0] - 2026-12-03

### Added

- Bilingual root launcher (`FindByName.bat`) with a Portuguese/English menu
- PowerShell variants for Portuguese and English, with coloured output and creation/modification dates
- Batch variants for Portuguese and English, for older Windows systems
- Search across every available drive, case-insensitive and by name
- Special characters treated literally (`*`, `?`, `[`, `]`)
- Timestamped results folder on the Desktop with one `.lnk` shortcut per result
- Shortcut name deduplication (`name.lnk`, `name(1).lnk`, …) and truncation of long names
- Confirmation prompt before it creates more than 200 shortcuts
- Exclusion of heavy system folders for speed
- Automatic fallback from PowerShell to Batch when PowerShell is unavailable

### Documentation

- Professional English README with banner, badges and demo image
- Full Portuguese README and a beginner guide (`COMECE-AQUI.md`)
- Technical design documentation (`DESIGN.md`)
- Contribution guidelines, security policy, code of conduct and changelog
- Issue and pull request templates, and a CI workflow for PowerShell analysis

### Security

- No file deletion, no file moves and no network access
- Temporary Batch helper files are removed after use
