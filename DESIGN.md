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

## Section 1: Banner Display (Lines 4-11)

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

**Why `-ForegroundColor`:** Colors differentiate information hierarchy — Cyan for borders (decorative), White for the title (primary), Gray for subtitle and author (secondary).

**Why this approach:** The banner provides immediate visual confirmation that the script loaded correctly and identifies the project and author. The spacing with `""` at the top and bottom adds visual separation from any previous console output.

---

## Section 2: User Input Loop (Lines 14-19)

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
- `$null` — user pressed Enter without typing
- Empty string `""` — user typed nothing
- Whitespace only `"   "` — user typed only spaces

Using `$searchTerm -eq ""` alone would miss whitespace-only input, which would produce no useful search results.

**Why `Read-Host`:** This cmdlet reads from the standard input stream (keyboard) and returns the raw string. It is the standard way to collect interactive input in PowerShell console scripts.

---

## Section 3: Status Messages (Lines 21-22)

```powershell
Write-Host "Searching for '$searchTerm' in all drives..." -ForegroundColor Yellow
Write-Host "This may take a few minutes..." -ForegroundColor Yellow
```

**What it does:** Informs the user that the search is starting and may take time.

**Why Yellow:** Yellow is a warning/advisory color in terminal conventions. It signals "in progress" without being alarming (Red) or indicating completion (Green).

**Why this matters:** Searching all drives recursively can take several minutes on large systems. Setting expectations prevents users from thinking the script is frozen.

---

## Section 4: Results Initialization (Line 25)

```powershell
$allResults = @()
```

**What it does:** Creates an empty array to accumulate results from all drives.

**Why `@()`:** The `@()` syntax creates an empty array literal in PowerShell. This is necessary because results come from multiple drives in a `foreach` loop and need to be combined into a single collection.

**Why not a generic `List`:** For the expected volume of results (hundreds to low thousands), an array with `+=` is simple and performant enough. A `System.Collections.Generic.List` would be more efficient for very large result sets but adds complexity.

---

## Section 5: Drive Enumeration (Lines 28-31)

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

## Section 6: Recursive File Search (Lines 34-46)

```powershell
try {
    $items = Get-ChildItem -Path $drivePath -Recurse -ErrorAction SilentlyContinue | 
            Where-Object { 
                $_.Name -like "*$searchTerm*" -or $_.Name -like "*$($searchTerm.ToLower())*" -or $_.Name -like "*$($searchTerm.ToUpper())*"
            } |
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

### 6.2: First `Where-Object` — Name Matching

```powershell
$_.Name -like "*$searchTerm*" -or $_.Name -like "*$($searchTerm.ToLower())*" -or $_.Name -like "*$($searchTerm.ToUpper())*"
```

**What it does:** Filters items whose name contains the search term as a substring.

**Why `-like` with wildcards:** The `-like` operator supports wildcard patterns. Wrapping the term in `*...*` performs a substring match — it matches any item whose name contains the search term anywhere.

**Why three conditions (original, ToLower, ToUpper):** This is technically redundant. PowerShell's `-like` operator is already case-insensitive by default on Windows. The three conditions produce the same result as a single `-like "*$searchTerm*"` check. This was likely included as an explicit safety measure to ensure case-insensitive matching regardless of system locale or PowerShell version.

**Why `$_.Name` instead of `$_.FullName`:** Matching against `.Name` (just the filename/foldername) rather than `.FullName` (full path) is more intuitive for users. A search for "documents" should match a folder named "documents" regardless of where it is located.

**Why not `-match` (regex):** The `-like` operator is simpler and more predictable for basic wildcard matching. Regex would be overkill and could introduce unexpected behavior if the user's search term contains regex metacharacters (e.g., dots, parentheses).

### 6.3: Second `Where-Object` — System Folder Exclusion

```powershell
$_.FullName -notlike "*\Windows\*" -and 
$_.FullName -notlike "*\Program Files\*" -and 
$_.FullName -notlike "*\Program Files (x86)\*" -and
$_.FullName -notlike "*\ProgramData\*"
```

**What it does:** Excludes results from Windows system directories.

**Why these four folders:**
- `\Windows\` — Contains the operating system itself. Thousands of files with system names that users rarely need to access directly.
- `\Program Files\` — Installed 64-bit applications. Typically not user-managed files.
- `\Program Files (x86)\` — Installed 32-bit applications. Same reasoning.
- `\ProgramData\` — Application configuration data. Not user-facing files.

**Why `-notlike` with wildcards on `FullName`:** Using `FullName` (the complete path) ensures we catch items nested anywhere within these directories, not just at the top level. The `*\...\*` pattern matches any path that contains the excluded folder name anywhere.

**Why not use `-Path` exclusions:** `Get-ChildItem` does not support excluding specific paths natively. The filtering must be done post-enumeration via `Where-Object`.

---

## Section 7: Error Handling for Drive Access (Lines 50-52)

```powershell
catch {
    Write-Host "Error accessing $drivePath : $($_.Exception.Message)" -ForegroundColor Red
}
```

**What it does:** Catches and displays any error that occurs while searching a specific drive.

**Why `try/catch` around each drive:** Some drives may be inaccessible (empty optical drives, disconnected network drives, locked volumes). The `try/catch` ensures that a failure on one drive does not prevent searching the remaining drives.

**Why `$_.Exception.Message`:** This extracts the human-readable error message from the caught exception. It provides useful diagnostic information (e.g., "Access to the path is denied") without exposing the full stack trace.

---

## Section 8: Results Display (Lines 55-65)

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

**Why `.Count` property:** Every PowerShell array has a `.Count` property. This is the idiomatic way to check array length. `-gt 0` is used instead of `-ne 0` for clarity — we only care about the positive case.

### 8.2: `$item.PSIsContainer`

**What it does:** Determines if the item is a directory (True) or file (False).

**Why `PSIsContainer`:** This is a built-in property of `System.IO.DirectoryInfo` and `System.IO.FileInfo` objects returned by `Get-ChildItem`. It is the PowerShell-native way to distinguish between files and folders without checking file extensions or types.

### 8.3: `$_.CreationTime` and `$_.LastWriteTime`

**What they do:** Show when the item was created and last modified.

**Why both:** Creation time indicates when the item was first placed there. Last write time indicates when it was last changed. Together they help the user identify the correct item, especially when multiple items share similar names.

---

## Section 9: Shortcuts Folder Creation (Lines 67-72)

```powershell
$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$shortcutsFolder = "$env:USERPROFILE\Desktop\Search_Results_$timestamp"

try {
    New-Item -Path $shortcutsFolder -ItemType Directory -Force | Out-Null
```

### 9.1: Timestamp Format

**What it does:** Generates a timestamp string like `20260817_143022`.

**Why `yyyyMMdd_HHmmss`:** This format is sortable (date first, then time), human-readable, and produces no special characters that could be invalid in folder names. Underscore separates date from time for readability.

### 9.2: `$env:USERPROFILE\Desktop`

**What it does:** Resolves the current user's Desktop path.

**Why `$env:USERPROFILE`:** This environment variable points to the user's profile directory (e.g., `C:\Users\Carlos`). Appending `\Desktop` targets the Desktop folder. This is more reliable than hardcoding `C:\Users\...\Desktop` because it works regardless of the username.

**Why place shortcuts on Desktop:** The Desktop is the most visible and accessible location for temporary output. Users can immediately see and interact with the results without navigating to a specific folder.

### 9.3: `New-Item -ItemType Directory -Force | Out-Null`

**What it does:** Creates the shortcuts folder.

**Why `-Force`:** Ensures the command succeeds even if the folder already exists (though the timestamp makes this unlikely).

**Why `| Out-Null`:** `New-Item` outputs the created directory object. Piping to `Out-Null` suppresses this output since we don't need to display or use the object.

---

## Section 10: COM Object for Shortcuts (Line 77)

```powershell
$shell = New-Object -ComObject WScript.Shell
```

**What it does:** Creates a Windows Script Host Shell COM object.

**Why COM object:** PowerShell does not have a native cmdlet to create `.lnk` shortcut files. The `WScript.Shell` COM object provides the `CreateShortcut()` method, which is the standard Windows API for shortcut creation.

**Why create it once outside the loop:** The COM object is expensive to instantiate. Creating it once and reusing it for all shortcuts is significantly more efficient than creating a new instance per shortcut.

---

## Section 11: Shortcut Name Generation (Lines 81-86)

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

## Section 12: Shortcut Deduplication (Lines 88-94)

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

## Section 13: Shortcut Creation (Lines 97-101)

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

## Section 14: Shortcut Progress Display (Line 103)

```powershell
Write-Host "Created shortcut: $(Split-Path $shortcutPath -Leaf)" -ForegroundColor Gray
```

**What it does:** Shows each shortcut as it's created.

**Why `Split-Path -Leaf`:** Extracts just the filename from the full path. Showing only the filename keeps the output clean — the full path would be redundant since all shortcuts are in the same folder.

**Why Gray color:** Progress messages are secondary information. Gray makes them visible without distracting from the main output.

---

## Section 15: Completion Summary (Lines 106-109)

```powershell
Write-Host "`n=== COMPLETED ===" -ForegroundColor Green
Write-Host "Total shortcuts created: $($allResults.Count)" -ForegroundColor Cyan
Write-Host "Shortcuts folder: $shortcutsFolder" -ForegroundColor Cyan
Write-Host "You can now access all found items from the shortcuts folder." -ForegroundColor Yellow
```

**What it does:** Displays a summary after all shortcuts are created.

**Why show the folder path:** Users need to know where the shortcuts were placed. The timestamp in the folder name means it's not a predictable path.

**Why Green for "COMPLETED":** Green universally signals success in terminal interfaces.

---

## Section 16: Optional Folder Open (Lines 112-115)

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

## Section 17: No Results Found (Lines 122-128)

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

**Why Red:** Red signals a "failure" state — no results found. It draws attention to the message.

---

## Section 18: Final Message (Line 130)

```powershell
Write-Host "`nSearch completed!" -ForegroundColor Green
```

**What it does:** Displays a final message indicating the script has finished.

**Why this exists:** The script may produce a lot of output. A clear final message signals that all processing is complete and the script is about to exit.

**Why `"`n` prefix:** The newline character adds visual separation from the previous output section.

---

## Design Decisions Summary

| Decision | Reasoning |
|---|---|
| PowerShell `.ps1` script | Native Windows automation language, no dependencies |
| `do-while` input loop | Ensures prompt appears before validation |
| `-like` operator over `-match` | Simpler, more predictable for substring matching |
| `-ErrorAction SilentlyContinue` | Graceful handling of permission-denied errors |
| System folder exclusion | Avoids noise from OS and installed application files |
| COM object for shortcuts | Only native Windows method to create `.lnk` files |
| Timestamped output folder | Prevents overwriting previous search results |
| Shortcut name truncation | Stays within Windows MAX_PATH limit |
| Deduplication counter | Handles multiple files with the same name |
| Desktop output location | Most visible and accessible for temporary results |
| Color-coded output | Visual hierarchy — Green=success, Red=error, Yellow=warning, Cyan=info, Gray=secondary |
