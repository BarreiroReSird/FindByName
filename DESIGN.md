# DESIGN.md - FindByName Script Technical Documentation

## Overview

FindByName is a file and folder search utility for Windows, available in PowerShell and Batch variants.
It searches across all filesystem drives by name, displays results with metadata, and creates `.lnk`
shortcut files on the Desktop for easy access.

**Author:** Carlos 'ReSird' Barreiro
**GitHub:** @BarreiroReSird

Both technical variants (PowerShell and Batch) and both language variants (ENG and PT) are authored
by Carlos Barreiro. If you received this project from a third party, the original source and author
information can be verified at the GitHub profile @BarreiroReSird.

---

## Section 1: Banner Display (Lines 10-17)

```powershell
Write-Host ""
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "            F I N D B Y N A M E" -ForegroundColor White
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "  Enhanced File/Folder Search" -ForegroundColor Gray
Write-Host "  by Carlos 'ReSird' Barreiro" -ForegroundColor Gray
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host ""
```

**What it does:** Displays a styled ASCII banner with the project name and author credit.

**Why `Write-Host`:** This cmdlet writes directly to the console host. Unlike `Write-Output`, it does not produce objects that could be captured or piped. This is the correct choice for user-facing display messages.

**Why `-ForegroundColor`:** Colors differentiate information hierarchy: Cyan for borders (decorative), White for the title (primary), Gray for subtitle and author (secondary).

**Why this approach:** The banner provides immediate visual confirmation that the script loaded correctly and identifies the project and author. The spacing with `""` at the top and bottom adds visual separation from any previous console output.

---

## Section 2: User Input Loop (Lines 20-25)

```powershell
do {
    $searchTerm = Read-Host "Enter folder/file name to search for (case insensitive)"
    if ([string]::IsNullOrWhiteSpace($searchTerm)) {
        Write-Host "Please enter a valid search term." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($searchTerm))
```

**What it does:** Prompts the user for a search term and loops until valid input is provided.

**Why `do-while` instead of `while`:** The loop body must execute at least once to prompt the user. A `while` loop would require initializing `$searchTerm` before the loop, which would either show no prompt on first iteration or require duplicated code.

**Why `[string]::IsNullOrWhiteSpace()`:** This .NET static method catches three invalid states in one call:

- `$null`: user pressed Enter without typing
- Empty string `""`: user typed nothing
- Whitespace only `"   "`: user typed only spaces

Using `$searchTerm -eq ""` alone would miss whitespace-only input, which would produce no useful search results.

**Why `Read-Host`:** This cmdlet reads from the standard input stream (keyboard) and returns the raw string. It is the standard way to collect interactive input in PowerShell console scripts.

---

## Section 3: Status Messages (Lines 27-28)

```powershell
Write-Host "Searching for '$searchTerm' in all drives..." -ForegroundColor Yellow
Write-Host "This may take a few minutes..." -ForegroundColor Yellow
```

**What it does:** Informs the user that the search is starting and may take time.

**Why Yellow:** Yellow is a warning/advisory color in terminal conventions. It signals "in progress" without being alarming (Red) or indicating completion (Green).

**Why this matters:** Searching all drives recursively can take several minutes on large systems. Setting expectations prevents users from thinking the script is frozen.

---

## Section 4: Results Initialization (Line 31)

```powershell
$allResults = @()
```

**What it does:** Creates an empty array to accumulate results from all drives.

**Why `@()`:** The `@()` syntax creates an empty array literal in PowerShell. This is necessary because results come from multiple drives in a `foreach` loop and need to be combined into a single collection.

**Why not a generic `List`:** For the expected volume of results (hundreds to low thousands), an array with `+=` is simple and performant enough. A `System.Collections.Generic.List` would be more efficient for very large result sets but adds complexity.

---

## Section 4b: Search Term Escaping (Lines 33-34)

```powershell
# Escape special characters in the term (e.g. * ? [ ]) so they are matched literally
$namePattern = "*$([System.Management.Automation.WildcardPattern]::Escape($searchTerm))*"
```

**What it does:** Builds the wildcard pattern used later for name matching, escaping any wildcard characters in the user's term so they are treated as literal text.

**Why this is necessary:** The `-like` operator treats `*`, `?`, `[` and `]` as wildcards. If the user typed `report?` or `file*`, those characters would act as wildcards and match far more items than intended (a lone `*` would match every file on the disk). `WildcardPattern::Escape()` prefixes each special character with a backtick so it is matched literally, while the surrounding `*...*` still performs the intended substring match.

**Why build the pattern once:** The pattern depends only on the search term, which does not change during the loop. Computing it once outside the drive loop avoids repeating the escape work for every item examined.

---

## Section 5: Drive Enumeration (Lines 37-40)

```powershell
$drives = Get-PSDrive -PSProvider FileSystem

foreach ($drive in $drives) {
    $drivePath = "$($drive.Name):\"
```

**What it does:** Gets all filesystem drives and iterates over each one.

**Why `Get-PSDrive -PSProvider FileSystem`:** This cmdlet returns all registered PSDrives. The `-PSProvider FileSystem` filter restricts results to actual filesystem drives (C:, D:, etc.), excluding registry drives, certificate stores, and other non-filesystem providers.

**Why `$($drive.Name):\`:** PowerShell drive names do not include the colon and backslash. The `Name` property returns just the letter (e.g., `C`), so we manually construct the Windows path format `C:\`. The `$()` subexpression operator is needed to access the property inside a double-quoted string.

**Why iterate drives individually instead of searching `C:\` root:** Windows mounts each physical disk/partition as a separate drive. Searching from the root of each drive ensures all mounted volumes are covered, including secondary disks, USB drives, and network mappings.

---

## Section 6: Recursive File Search (Lines 43-53)

```powershell
try {
    $items = Get-ChildItem -Path $drivePath -Recurse -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -like $namePattern } |
            Where-Object {
                $_.FullName -notlike "*\Windows\*" -and
                $_.FullName -notlike "*\Program Files\*" -and
                $_.FullName -notlike "*\Program Files (x86)\*" -and
                $_.FullName -notlike "*\ProgramData\*"
            }
```

### 6.1: `Get-ChildItem` Command

**What it does:** Recursively enumerates all files and folders starting from the drive root.

**Why `-Recurse`:** Without this flag, `Get-ChildItem` only returns immediate children of the path. The `-Recurse` flag makes it traverse the entire directory tree.

**Why `-ErrorAction SilentlyContinue`:** During recursive traversal, the script will encounter directories it cannot access (permission denied, symbolic links to non-existent targets, etc.). This flag suppresses error messages for inaccessible items and continues processing. Without it, the script would halt or flood the console with red error messages.

### 6.2: First `Where-Object`: Name Matching

```powershell
$_.Name -like $namePattern
```

**What it does:** Filters items whose name contains the search term as a substring.

**Why `-like` with wildcards:** The `-like` operator supports wildcard patterns. `$namePattern` was built in Section 4b as `*...*` around the escaped term, which performs a substring match: it matches any item whose name contains the search term anywhere.

**Why a single condition:** Earlier versions repeated the match three times (original, `.ToLower()` and `.ToUpper()`). That was redundant because PowerShell's `-like` operator is already case-insensitive by default on Windows. A single comparison against the pre-built, escaped pattern gives the same result with less work and avoids the wildcard-matching bug described in Section 4b.

**Why `$_.Name` instead of `$_.FullName`:** Matching against `.Name` (just the filename/foldername) rather than `.FullName` (full path) is more intuitive for users. A search for "documents" should match a folder named "documents" regardless of where it is located.

**Why not `-match` (regex):** The `-like` operator is simpler and more predictable for basic wildcard matching. Regex would be overkill and could introduce unexpected behavior if the user's search term contains regex metacharacters (e.g., dots, parentheses).

### 6.3: Second `Where-Object`: System Folder Exclusion

```powershell
$_.FullName -notlike "*\Windows\*" -and
$_.FullName -notlike "*\Program Files\*" -and
$_.FullName -notlike "*\Program Files (x86)\*" -and
$_.FullName -notlike "*\ProgramData\*"
```

**What it does:** Excludes results from Windows system directories.

**Why these four folders:**

- `\Windows\`: Contains the operating system itself. Thousands of files with system names that users rarely need to access directly.
- `\Program Files\`: Installed 64-bit applications. Typically not user-managed files.
- `\Program Files (x86)\`: Installed 32-bit applications. Same reasoning.
- `\ProgramData\`: Application configuration data. Not user-facing files.

**Why `-notlike` with wildcards on `FullName`:** Using `FullName` (the complete path) ensures we catch items nested anywhere within these directories, not just at the top level. The `*\...\*` pattern matches any path that contains the excluded folder name anywhere.

**Why not use `-Path` exclusions:** `Get-ChildItem` does not support excluding specific paths natively. The filtering must be done post-enumeration via `Where-Object`.

**Batch equivalent:** The Batch variant applies the same exclusion with `findstr /v /c:"..."`. Each excluded path must end with a **double** backslash in the `findstr` argument (for example `/c:"\Windows\\"`). A single trailing backslash before the closing quote is read by `cmd.exe` as an escaped quote (`\"`), which merges the arguments and breaks the filter (`FINDSTR: Cannot open Files"`). The double backslash makes `findstr` see a literal trailing backslash and keeps the exclusion working.

---

## Section 7: Error Handling for Drive Access (Lines 57-59)

```powershell
catch {
    Write-Host "Error accessing $drivePath : $($_.Exception.Message)" -ForegroundColor Red
}
```

**What it does:** Catches and displays any error that occurs while searching a specific drive.

**Why `try/catch` around each drive:** Some drives may be inaccessible (empty optical drives, disconnected network drives, locked volumes). The `try/catch` ensures that a failure on one drive does not prevent searching the remaining drives.

**Why `$_.Exception.Message`:** This extracts the human-readable error message from the caught exception. It provides useful diagnostic information (e.g., "Access to the path is denied") without exposing the full stack trace.

---

## Section 8: Results Display (Lines 62-72)

```powershell
if ($allResults.Count -gt 0) {
    Write-Host "`n=== SEARCH RESULTS ===" -ForegroundColor Green
    Write-Host "Found $($allResults.Count) items matching '$searchTerm':`n" -ForegroundColor Cyan

    foreach ($item in $allResults) {
        $type = if ($item.PSIsContainer) { "Folder" } else { "File" }
        Write-Host "$type : $($item.FullName)" -ForegroundColor White
        Write-Host "   Created: $($item.CreationTime)" -ForegroundColor Gray
        Write-Host "   Modified: $($item.LastWriteTime)" -ForegroundColor Gray
        Write-Host ""
    }
```

### 8.1: `$allResults.Count -gt 0`

**What it does:** Checks if any results were found.

**Why `.Count` property:** Every PowerShell array has a `.Count` property. This is the idiomatic way to check array length. `-gt 0` is used instead of `-ne 0` for clarity, because we only care about the positive case.

### 8.2: `$item.PSIsContainer`

**What it does:** Determines if the item is a directory (True) or file (False).

**Why `PSIsContainer`:** This is a built-in property of `System.IO.DirectoryInfo` and `System.IO.FileInfo` objects returned by `Get-ChildItem`. It is the PowerShell-native way to distinguish between files and folders without checking file extensions or types.

### 8.3: `$_.CreationTime` and `$_.LastWriteTime`

**What they do:** Show when the item was created and last modified.

**Why both:** Creation time indicates when the item was first placed there. Last write time indicates when it was last changed. Together they help the user identify the correct item, especially when multiple items share similar names.

---

## Section 8b: Result Safety Cap (Lines 74-85)

```powershell
# Safety cap: if there are too many results, ask for confirmation before creating shortcuts
$maxResults = 200
if ($allResults.Count -gt $maxResults) {
    Write-Host "`nWarning: $($allResults.Count) items were found (more than $maxResults)." -ForegroundColor Yellow
    Write-Host "Creating that many shortcuts may take a while and clutter the Desktop." -ForegroundColor Yellow
    $confirm = Read-Host "Continue? (Y/N)"
    if ($confirm -ne "Y" -and $confirm -ne "y") {
        Write-Host "Operation cancelled by the user. No shortcuts were created." -ForegroundColor Red
        Write-Host "`nSearch completed!" -ForegroundColor Green
        exit
    }
}
```

**What it does:** Stops before creating shortcuts when more than 200 results were found, and asks the user to confirm.

**Why a cap is needed:** Without it, a broad term (or a wildcard-heavy one) could match thousands of items and flood the Desktop with thousands of `.lnk` files, which is slow and unhelpful.

**Why 200:** It is high enough to cover realistic searches but low enough to catch runaway result sets before they become a problem. The value is held in `$maxResults` so it is easy to tune.

**Why `exit`:** If the user declines, the script ends cleanly without creating any shortcuts, after printing a completion message consistent with the normal exit path.

**Why this differs from the Batch version:** The Batch equivalent uses a `:afterMain` label and `goto` instead of `exit`, because the batch script still needs to delete its temporary results file before finishing.

---

## Section 9: Shortcuts Folder Creation (Lines 88-92)

```powershell
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$shortcutsFolder = "$([Environment]::GetFolderPath('Desktop'))\Search_Results_$timestamp"

try {
    New-Item -Path $shortcutsFolder -ItemType Directory -Force | Out-Null
```

### 9.1: Timestamp Format

**What it does:** Generates a timestamp string like `20260817_143022`.

**Why `yyyyMMdd_HHmmss`:** This format is sortable (date first, then time), human-readable, and produces no special characters that could be invalid in folder names. Underscore separates date from time for readability.

### 9.2: `[Environment]::GetFolderPath('Desktop')`

**What it does:** Resolves the current user's Desktop path.

**Why `[Environment]::GetFolderPath('Desktop')`:** This .NET call asks Windows for the actual Desktop folder location instead of assuming it. Appending `\Desktop` to `$env:USERPROFILE` only works on an English installation; on a Portuguese system the folder is named `Ambiente de Trabalho`, so a hardcoded `\Desktop` would point to a path that does not exist. `GetFolderPath` returns the correct, localized path on any system and language.

**Batch equivalent:** The Batch variants resolve the same folder by reading the `Desktop` value from `HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders` (falling back to `Shell Folders` and then `%USERPROFILE%\Desktop`). This keeps every variant pointing at the real Desktop, even when it is redirected or localized.

**Why place shortcuts on Desktop:** The Desktop is the most visible and accessible location for temporary output. Users can immediately see and interact with the results without navigating to a specific folder.

### 9.3: `New-Item -ItemType Directory -Force | Out-Null`

**What it does:** Creates the shortcuts folder.

**Why `-Force`:** Ensures the command succeeds even if the folder already exists (though the timestamp makes this unlikely).

**Why `| Out-Null`:** `New-Item` outputs the created directory object. Piping to `Out-Null` suppresses this output since we don't need to display or use the object.

---

## Section 10: COM Object for Shortcuts (Line 97)

```powershell
$shell = New-Object -ComObject WScript.Shell
```

**What it does:** Creates a Windows Script Host Shell COM object.

**Why COM object:** PowerShell does not have a native cmdlet to create `.lnk` shortcut files. The `WScript.Shell` COM object provides the `CreateShortcut()` method, which is the standard Windows API for shortcut creation.

**Why create it once outside the loop:** The COM object is expensive to instantiate. Creating it once and reusing it for all shortcuts is significantly more efficient than creating a new instance per shortcut.

---

## Section 11: Shortcut Name Generation (Lines 101-106)

```powershell
$originalName = $item.Name
$shortcutName = if ($originalName.Length -gt 50) {
    $originalName.Substring(0, 47) + "..."
} else {
    $originalName
}
```

**What it does:** Truncates long filenames to 50 characters for the shortcut name.

**Why 50 characters:** Windows has a maximum path length of 260 characters (MAX_PATH). The shortcuts folder path plus the shortcut name plus `.lnk` extension must stay within this limit. A 50-character limit provides a safe margin while keeping names descriptive.

**Why `Substring(0, 47) + "..."`:** Keeps the first 47 characters and appends `...` to indicate truncation. The ellipsis visually signals that the name was shortened, helping users understand why the shortcut name differs from the original.

---

## Section 12: Shortcut Deduplication (Lines 109-114)

```powershell
$shortcutPath = "$shortcutsFolder\$shortcutName.lnk"
$counter = 1
while (Test-Path $shortcutPath) {
    $shortcutPath = "$shortcutsFolder\$shortcutName($counter).lnk"
    $counter++
}
```

**What it does:** Ensures each shortcut has a unique filename.

**Why this matters:** Multiple files can share the same name in different directories. Without deduplication, a later shortcut would overwrite an earlier one, losing results.

**Why `while (Test-Path ...)`:** `Test-Path` checks if a file already exists at the target path. The loop increments a counter until an unused name is found. For example, if `document.lnk` exists, it tries `document(1).lnk`, then `document(2).lnk`, etc.

**Why `$counter` starts at 1:** The base name (without counter) is tried first. If it exists, `(1)` is the first alternative, matching the convention used by Windows Explorer for duplicate file names.

---

## Section 13: Shortcut Creation (Lines 117-121)

```powershell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = $item.FullName
$shortcut.WorkingDirectory = $item.DirectoryName
$shortcut.Description = "Search result for '$searchTerm' - $($item.FullName)"
$shortcut.Save()
```

**What it does:** Creates a `.lnk` shortcut file pointing to the found item.

**Why `$item.FullName` as `TargetPath`:** The shortcut must point to the absolute path of the item, not just its name. This ensures the shortcut works regardless of the current working directory.

**Why `$item.DirectoryName` as `WorkingDirectory`:** Sets the working directory for the shortcut target. If the target is an executable, it will start in this directory. For folders, this is the parent directory.

**Why `Description`:** The description field stores metadata about the shortcut. It's visible in the tooltip when hovering over the shortcut in Explorer and helps users understand what the shortcut points to.

**Why `.Save()`:** The COM object builds the shortcut in memory. `.Save()` writes it to disk. Without this call, no `.lnk` file would be created.

---

## Section 14: Shortcut Progress Display (Line 123)

```powershell
Write-Host "Created shortcut: $(Split-Path $shortcutPath -Leaf)" -ForegroundColor Gray
```

**What it does:** Shows each shortcut as it's created.

**Why `Split-Path -Leaf`:** Extracts just the filename from the full path. Showing only the filename keeps the output clean, since the full path would be redundant since all shortcuts are in the same folder.

**Why Gray color:** Progress messages are secondary information. Gray makes them visible without distracting from the main output.

---

## Section 15: Results CSV Export

```powershell
$csvPath = "$shortcutsFolder\results.csv"
$csvLines = @('"Name","Type","Path"')
foreach ($item in $allResults) {
    $csvType = if ($item.PSIsContainer) { "Folder" } else { "File" }
    $csvLines += '"{0}","{1}","{2}"' -f $item.Name, $csvType, $item.FullName
}
$utf8Bom = New-Object System.Text.UTF8Encoding -ArgumentList $true
[System.IO.File]::WriteAllLines($csvPath, $csvLines, $utf8Bom)
```

**What it does:** Writes a `results.csv` file next to the shortcuts, with one row per found item.

**Why CSV:** Shortcuts are great for opening items, but a spreadsheet is better for reviewing, filtering and reusing the list (for example, pasting paths into another tool or sharing the results).

**Why quote every field:** Names and paths can contain commas. Quoting every field keeps the CSV valid regardless of content. Windows file names cannot contain `"`, so no escaping is needed.

**Why UTF-8 with BOM:** `[System.Text.UTF8Encoding]::new($true)` emits the byte-order mark. Without it, Excel may misread accented characters (common in Portuguese paths) and show mojibake. `New-Object` is used instead of `::new()` because the script targets PowerShell 3.0+, where the static `new()` method does not exist.

**Why `[System.IO.File]::WriteAllLines`:** Writes the whole file in one call instead of looping with `Add-Content`, which is faster and avoids repeated file opens.

---

## Section 16: Completion Summary (Lines 137-140)

```powershell
Write-Host "`n=== COMPLETED ===" -ForegroundColor Green
Write-Host "Total shortcuts created: $($allResults.Count)" -ForegroundColor Cyan
Write-Host "Shortcuts folder: $shortcutsFolder" -ForegroundColor Cyan
Write-Host "Results list exported to: $csvPath" -ForegroundColor Cyan
Write-Host "You can now access all found items from the shortcuts folder." -ForegroundColor Yellow
```

**What it does:** Displays a summary after all shortcuts are created.

**Why show the folder path:** Users need to know where the shortcuts were placed. The timestamp in the folder name means it's not a predictable path.

**Why Green for "COMPLETED":** Green universally signals success in terminal interfaces.

---

## Section 17: Optional Folder Open (Lines 132-135)

```powershell
$openFolder = Read-Host "`nOpen shortcuts folder? (Y/N)"
if ($openFolder -eq "Y" -or $openFolder -eq "y") {
    explorer $shortcutsFolder
}
```

**What it does:** Asks the user if they want to open the shortcuts folder in Windows Explorer.

**Why offer this:** After creating shortcuts, the natural next step is to view them. Offering to open the folder saves the user from manually navigating to it.

**Why check both `"Y"` and `"y"`:** `Read-Host` returns the raw string without normalization. Both uppercase and lowercase Y must be checked for usability.

**Why `explorer`:** This is the Windows Explorer command. Running it with a folder path opens that folder in a new Explorer window. It's the most direct way to open a directory in the GUI.

---

## Section 18: No Results Found (Lines 143-147)

```powershell
} else {
    Write-Host "`nNo items found matching '$searchTerm'." -ForegroundColor Red
    Write-Host "Suggestions:" -ForegroundColor Yellow
    Write-Host "- Try different search terms"
    Write-Host "- Check spelling"
    Write-Host "- The item might be in a protected system folder"
}
```

**What it does:** Handles the case where no matches were found.

**Why suggestions:** Users may not know why their search failed. Common reasons include:

- Typo in the search term
- The item is in a system folder that was excluded
- The item doesn't exist on this machine

**Why Red:** Red signals a "failure" state: no results found. It draws attention to the message.

---

## Section 19: Final Message (Line 150)

```powershell
Write-Host "`nSearch completed!" -ForegroundColor Green
```

**What it does:** Displays a final message indicating the script has finished.

**Why this exists:** The script may produce a lot of output. A clear final message signals that all processing is complete and the script is about to exit.

**Why `"`n` prefix:** The newline character adds visual separation from the previous output section.

---

## Section 20: Root Launcher (`FindByName.bat`)

```bat
:menu
cls
echo   Escolha o idioma  /  Choose your language:
echo     [1] Portugues
echo     [2] English
echo     [0] Sair / Exit
set /p "lang=  Opcao / Option: "

if "%lang%"=="1" goto runPT
if "%lang%"=="2" goto runENG
if "%lang%"=="0" goto bye
goto menu
```

**What it does:** Presents a bilingual menu, then runs the matching language variant of the tool.

**Why a launcher exists:** The project ships four script files (PT/ENG and PowerShell/Batch). A new user does not know which one to pick. The launcher gives a single, double-clickable entry point that works both for an English-speaking and a Portuguese-speaking audience, and hides the folder layout.

**Why a menu instead of automatic language detection:** Language could be inferred from environment variables or the system locale, but those are not reliable on all Windows versions and can guess wrong. An explicit menu is unambiguous and needs no configuration.

**Why `-ExecutionPolicy Bypass`:** The launcher runs the PowerShell variant as `powershell -NoProfile -ExecutionPolicy Bypass -File "..."`. This avoids the default execution-policy error that blocks unsigned local scripts, without changing any system-wide setting.

**Why a Batch fallback:** Before starting a variant, the launcher asks PowerShell for `$PSVersionTable.PSVersion.Major`. If PowerShell is missing or its major version is lower than 3, the launcher calls the matching `.bat` variant with `call`, so the tool still works on minimal or older systems. Version 3.0 is the minimum because the scripts use `[string]::IsNullOrWhiteSpace`, which depends on .NET 4.0.

---

## Design Decisions Summary

| Decision                          | Reasoning                                                                               |
| --------------------------------- | --------------------------------------------------------------------------------------- |
| PowerShell `.ps1` script          | Native Windows automation language, no dependencies                                     |
| `do-while` input loop             | Ensures prompt appears before validation                                                |
| `-like` operator over `-match`    | Simpler, more predictable for substring matching                                        |
| `-ErrorAction SilentlyContinue`   | Graceful handling of permission-denied errors                                           |
| System folder exclusion           | Avoids noise from OS and installed application files                                    |
| COM object for shortcuts          | Only native Windows method to create `.lnk` files                                       |
| Timestamped output folder         | Prevents overwriting previous search results                                            |
| Shortcut name truncation          | Stays within Windows MAX_PATH limit                                                     |
| Deduplication counter             | Handles multiple files with the same name                                               |
| Desktop output location           | Most visible and accessible for temporary results                                       |
| Color-coded output                | Visual hierarchy: Green=success, Red=error, Yellow=warning, Cyan=info, Gray=secondary  |
| Escape wildcard chars             | Stops `*`, `?`, `[`, `]` in user input from acting as wildcards                         |
| Localize Desktop path             | PowerShell uses `GetFolderPath`; Batch reads the known-folder registry value            |
| PowerShell version check          | Falls back to Batch when PowerShell is older than 3.0, matching the script requirements |
| 200-result safety cap             | Prevents flooding the Desktop with thousands of shortcuts                               |
| CSV results export                | Gives users a reusable list that opens cleanly in Excel                                 |
| Root bilingual launcher           | Single double-click entry point; no language guesswork needed                           |
| Batch double backslash in findstr | A trailing `\` before a quote is an escaped quote in `cmd.exe`, which breaks the filter |
