# Security Policy

## Supported versions

| Version | Supported |
| --- | --- |
| 1.x | Yes |
| Older or unversioned copies | No |

## Reporting a vulnerability

Please **do not open a public issue** for security problems.

Use GitHub's private vulnerability reporting:

1. Open the repository's **Security** tab.
2. Click **Report a vulnerability**.
3. Describe the issue, its impact, and how to reproduce it.

Please include:

- A description of the problem and its impact
- Steps to reproduce
- The affected variant (root launcher, PT/ENG, PowerShell/Batch)
- Your Windows version
- A possible fix, if you have one

We aim to respond within 7 days on a best-effort basis.

## Scope

In scope:

- The scripts and the root launcher
- Shortcut creation and temporary files
- Privilege handling and any behaviour that could damage or expose user data

Out of scope:

- SmartScreen or antivirus warnings caused by the expected temporary VBS file
- The need for administrator rights to read protected system folders
- Copies obtained from third parties instead of the official repository
- Data loss caused by a user manually deleting files

## Safety design

FindByName is intentionally conservative:

- It does **not** delete or move files.
- It does **not** make network connections.
- It only reads file and folder names and creates `.lnk` shortcuts.
- Temporary files created by the Batch variant are removed at the end of the run.

## Verifying authenticity

The official and updated source is:

**https://github.com/BarreiroReSird/FindByName**

If you received this project from another source, verify it against the official repository before running it.
