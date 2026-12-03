<div align="center">

<img src="assets/banner.svg" alt="FindByName - find missing files and leftover folders on Windows" width="100%">

<h1>FindByName</h1>

<p><strong>Find missing files and leftover folders from uninstalled programs — across every Windows drive.</strong></p>

<p>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License: MIT"></a>
  <a href="#supported-systems"><img src="https://img.shields.io/badge/platform-Windows%207%2B-0ea5e9.svg" alt="Platform: Windows 7+"></a>
  <a href="#supported-systems"><img src="https://img.shields.io/badge/PowerShell-5.1%2B-5391FE.svg" alt="PowerShell 5.1+"></a>
  <a href="README.pt.md"><img src="https://img.shields.io/badge/languages-PT%20%7C%20EN-22c55e.svg" alt="Languages: PT and EN"></a>
  <a href="#quick-start-windows"><img src="https://img.shields.io/badge/install-none-8b5cf6.svg" alt="No installation"></a>
</p>

<p><strong>Português:</strong> <a href="README.pt.md">Leia em português</a> · <a href="COMECE-AQUI.md">Comece aqui</a></p>

</div>

---

## Why FindByName?

Uninstalling a program often leaves folders and files behind. And when a file "disappears", you usually remember its name but not where it went.

FindByName searches **all your drives by name** and creates a folder of **shortcuts** on your Desktop, so you can inspect and clean things up safely — without moving or deleting anything automatically.

> [!NOTE]
> FindByName never deletes or moves your files. It only reads names and creates shortcuts. You stay in control.

## See it in action

<img src="assets/demo.svg" alt="FindByName console output example" width="100%">

## Quick start (Windows)

1. Download the project: **Code → Download ZIP**, then extract it anywhere.
2. Double-click **`FindByName.bat`**.
3. Choose **`1` for Portuguese** or **`2` for English**, type the name you are looking for, and press **Enter**.

The results appear on screen and a timestamped folder of shortcuts is created on your Desktop.

> [!TIP]
> For full results across protected system folders, right-click `FindByName.bat` and choose **Run as administrator**. Normal searches do not require administrator rights.

## What it does

- Searches every available drive (C:, D:, E:, USB drives, mapped network drives)
- Matches files and folders by **name**, case-insensitively
- Treats `*`, `?`, `[` and `]` as literal characters, not wildcards
- Skips heavy system folders for speed (`\Windows\`, `\Program Files\`, `\Program Files (x86)\`, `\ProgramData\`)
- Shows each item's path and, in the PowerShell variant, creation and modification dates
- Creates a timestamped folder on the Desktop (`Search_Results_YYYYMMDD_HHMMSS` or `Resultados_Pesquisa_AAAAMMDD_HHMMSS`)
- Creates one `.lnk` shortcut per result, deduplicating repeated names (`photo.jpg.lnk`, `photo.jpg(1).lnk`, …)
- Asks for confirmation before creating more than 200 shortcuts

## Supported systems

| Windows version | Recommended variant |
| --- | --- |
| Windows 11, 10, 8.1, 8 | PowerShell (selected automatically) |
| Windows 7 SP1 or newer | PowerShell (selected automatically) |
| Windows Vista | PowerShell if installed, otherwise Batch |
| Windows XP, Server 2003/2008 | Batch |
| Windows 2000 or older | Batch (untested) |
| Linux, macOS, FreeBSD | Not supported yet |

The root launcher tries PowerShell first and falls back to Batch automatically. The PowerShell variant is the most complete; the Batch variant exists for older systems where PowerShell is unavailable or outdated.

## Project structure

```text
FindByName/
├── FindByName.bat              # Bilingual launcher (PT/EN)
├── PT/
│   ├── PowerShell/FindByName.ps1
│   └── Batch/FindByName.bat
├── ENG/
│   ├── PowerShell/FindByName.ps1
│   └── Batch/FindByName.bat
├── assets/                     # Banner and demo images
├── DESIGN.md                   # Technical design documentation
├── COMECE-AQUI.md              # Beginner guide (Portuguese)
├── README.pt.md                # Portuguese README
├── CONTRIBUTING.md
├── SECURITY.md
├── CHANGELOG.md
├── CODE_OF_CONDUCT.md
└── LICENSE
```

## Safety and antivirus

- The Batch variant writes a small temporary `.vbs` file to `%temp%` to create `.lnk` shortcuts. This is the only practical way to create shortcuts in plain batch, but it can look suspicious to Windows Defender or SmartScreen.
- If a warning appears, confirm that you downloaded the project from **github.com/BarreiroReSird/FindByName**.
- FindByName does **not** delete, move, or upload any files. It makes no network connections.

See [SECURITY.md](SECURITY.md) for the security policy and how to report an issue privately.

## FAQ

**Does it delete anything?**
No. It only searches and creates shortcuts.

**Why shortcuts instead of moving files?**
Shortcuts are non-destructive: deleting a shortcut never touches the original file.

**Does it search inside file contents?**
No, only file and folder names.

**Why are `Windows` and `Program Files` skipped?**
For speed, and because results there are rarely useful to regular users. You can edit the script to include them.

**Can I run it from a USB drive?**
Yes. Copy the project folder to the drive and run `FindByName.bat`; it searches every drive currently connected.

**Where are the results?**
In a timestamped folder on your Desktop.

## Documentation

- [COMECE-AQUI.md](COMECE-AQUI.md) — step-by-step guide for non-technical users (Portuguese)
- [README.pt.md](README.pt.md) — full Portuguese documentation
- [DESIGN.md](DESIGN.md) — technical explanation of every command and design decision
- [CHANGELOG.md](CHANGELOG.md) — version history
- [SECURITY.md](SECURITY.md) — how to report a security issue

## Contributing

Contributions are welcome, in Portuguese or English. Please read [CONTRIBUTING.md](CONTRIBUTING.md) and [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) first.

## License

Released under the [MIT License](LICENSE). © 2026 Carlos 'ReSird' Barreiro.
