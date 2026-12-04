# Contribute to FindByName

Obrigado pelo interesse! / Thanks for your interest!

You can contribute in **Portuguese or English**. Issues, ideas, documentation fixes and pull requests are all welcome.

## Ways to contribute

- Report a bug
- Suggest a feature
- Improve the documentation or translations
- Submit code

## Before you start

- Search the [existing issues](https://github.com/BarreiroReSird/FindByName/issues) to avoid duplicates.
- Read the [README](README.md) and the [FAQ](README.md#faq).
- Use the issue templates when you open a new issue.

## Report a bug

Please include:

- What happened, and what you expected instead
- Steps to reproduce
- Which variant you used (root launcher, PT/ENG, PowerShell/Batch)
- Your Windows version
- Any error message or screenshot

## Suggest a feature

Explain the problem first, then your idea and any alternatives. The current scope is deliberately small: **search by name and create shortcuts**. Features that delete or move files are out of scope for now.

## Development

There is no build step and no external dependencies.

Requirements:

- Windows with PowerShell 3.0 or newer (5.1 recommended; PowerShell 7 works too)
- `cmd.exe` for the Batch variants

Repository layout:

```text
PT/PowerShell/FindByName.ps1
PT/Batch/FindByName.bat
ENG/PowerShell/FindByName.ps1
ENG/Batch/FindByName.bat
FindByName.bat
```

Run a variant directly, or use the root launcher:

```bat
FindByName.bat
```

## Test checklist

Before you open a pull request, please test the behaviour you changed:

- [ ] All four variants still start and run
- [ ] Empty input is rejected
- [ ] Terms with spaces and special characters (`*`, `?`, `[`, `]`) are handled literally
- [ ] Paths with spaces and accented characters work
- [ ] The timestamped results folder is created on the Desktop
- [ ] Shortcuts open the correct target
- [ ] Duplicate names are deduplicated (`name.lnk`, `name(1).lnk`, …)
- [ ] The 200-result confirmation still works (lower the threshold temporarily to test)
- [ ] Normal search works without administrator rights, and as administrator

## Code style

- Keep console messages **ASCII-only** (no accents) for compatibility with older Windows code pages.
- PowerShell: 4-space indentation, no external modules.
- Batch: keep CRLF line endings and be careful with delayed expansion.
- Keep the PT and ENG variants in sync when behaviour changes.
- Do not add dependencies or network access.
- Do not require administrator rights for normal searches.
- Update the documentation when behaviour changes: `README.md`, `README.pt.md`, `CHANGELOG.md` and `DESIGN.md`.

## Commit messages

Use clear, conventional commit messages:

```text
feat: add confirmation before shortcut creation
fix: handle names with brackets correctly
docs: clarify administrator permissions
```

## Pull requests

- Keep one topic per pull request.
- Describe what changed and how you tested it.
- Update the documentation and changelog.
- Do not commit generated files, temporary files or secrets.
- Maintainers may ask for adjustments before a merge.

## Code of conduct

If you participate, you agree to follow the [Code of Conduct](CODE_OF_CONDUCT.md).
