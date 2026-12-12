# FindByName - PowerShell version (ENG)
# Author: Carlos 'ReSird' Barreiro
# GitHub: @BarreiroReSird
#
# Search utility for files and folders across all Windows drives.
# Creates shortcuts (.lnk) to found items on the Desktop.
#
# Enhanced Search Script with User Input and Shortcuts Creation

Write-Host ""
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "            F I N D B Y N A M E" -ForegroundColor White
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host "  Enhanced File/Folder Search" -ForegroundColor Gray
Write-Host "  by Carlos 'ReSird' Barreiro" -ForegroundColor Gray
Write-Host "  ============================================" -ForegroundColor Cyan
Write-Host ""

# Get user input for search term
do {
    $searchTerm = Read-Host "Enter folder/file name to search for (case insensitive)"
    if ([string]::IsNullOrWhiteSpace($searchTerm)) {
        Write-Host "Please enter a valid search term." -ForegroundColor Red
    }
} while ([string]::IsNullOrWhiteSpace($searchTerm))

Write-Host "Searching for '$searchTerm' in all drives..." -ForegroundColor Yellow
Write-Host "This may take a few minutes..." -ForegroundColor Yellow

# Initialize results array
$allResults = @()

# Escape special characters in the term (e.g. * ? [ ]) so they are matched literally
$namePattern = "*$([System.Management.Automation.WildcardPattern]::Escape($searchTerm))*"

# Get all available drives
$drives = Get-PSDrive -PSProvider FileSystem

foreach ($drive in $drives) {
    $drivePath = "$($drive.Name):\"
    Write-Host "Searching in $drivePath..." -ForegroundColor Cyan
    
    try {
        # Search for folders and files (excluding system folders with low priority)
        $items = Get-ChildItem -Path $drivePath -Recurse -ErrorAction SilentlyContinue | 
                Where-Object { $_.Name -like $namePattern } |
                Where-Object { 
                    # Skip Windows system folders (low priority)
                    $_.FullName -notlike "*\Windows\*" -and 
                    $_.FullName -notlike "*\Program Files\*" -and 
                    $_.FullName -notlike "*\Program Files (x86)\*" -and
                    $_.FullName -notlike "*\ProgramData\*"
                }
        
        $allResults += $items
    }
    catch {
        Write-Host "Error accessing $drivePath : $($_.Exception.Message)" -ForegroundColor Red
    }
}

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
    
    # Create shortcuts folder on Desktop
    $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
    $shortcutsFolder = "$([Environment]::GetFolderPath('Desktop'))\Search_Results_$timestamp"
    
    try {
        New-Item -Path $shortcutsFolder -ItemType Directory -Force | Out-Null
        Write-Host "`n=== CREATING SHORTCUTS ===" -ForegroundColor Green
        Write-Host "Creating shortcuts in: $shortcutsFolder" -ForegroundColor Cyan
        
        # Create Shell object for shortcuts
        $shell = New-Object -ComObject WScript.Shell
        
        foreach ($item in $allResults) {
            # Generate shortcut name (truncated if too long)
            $originalName = $item.Name
            $shortcutName = if ($originalName.Length -gt 50) { 
                $originalName.Substring(0, 47) + "..." 
            } else { 
                $originalName 
            }
            
            # Ensure unique shortcut name
            $shortcutPath = "$shortcutsFolder\$shortcutName.lnk"
            $counter = 1
            while (Test-Path $shortcutPath) {
                $shortcutPath = "$shortcutsFolder\$shortcutName($counter).lnk"
                $counter++
            }
            
            # Create shortcut
            $shortcut = $shell.CreateShortcut($shortcutPath)
            $shortcut.TargetPath = $item.FullName
            $shortcut.WorkingDirectory = $item.DirectoryName
            $shortcut.Description = "Search result for '$searchTerm' - $($item.FullName)"
            $shortcut.Save()
            
            Write-Host "Created shortcut: $(Split-Path $shortcutPath -Leaf)" -ForegroundColor Gray
        }
        
        # Export results list to CSV (UTF-8 with BOM so Excel reads accents correctly)
        $csvPath = "$shortcutsFolder\results.csv"
        $csvLines = @('"Name","Type","Path"')
        foreach ($item in $allResults) {
            $csvType = if ($item.PSIsContainer) { "Folder" } else { "File" }
            $csvLines += '"{0}","{1}","{2}"' -f $item.Name, $csvType, $item.FullName
        }
        $utf8Bom = New-Object System.Text.UTF8Encoding -ArgumentList $true
        [System.IO.File]::WriteAllLines($csvPath, $csvLines, $utf8Bom)
        
        Write-Host "`n=== COMPLETED ===" -ForegroundColor Green
        Write-Host "Total shortcuts created: $($allResults.Count)" -ForegroundColor Cyan
        Write-Host "Shortcuts folder: $shortcutsFolder" -ForegroundColor Cyan
        Write-Host "Results list exported to: $csvPath" -ForegroundColor Cyan
        Write-Host "You can now access all found items from the shortcuts folder." -ForegroundColor Yellow
        
        # Ask if user wants to open the shortcuts folder
        $openFolder = Read-Host "`nOpen shortcuts folder? (Y/N)"
        if ($openFolder -eq "Y" -or $openFolder -eq "y") {
            explorer $shortcutsFolder
        }
        
    }
    catch {
        Write-Host "Error creating shortcuts: $($_.Exception.Message)" -ForegroundColor Red
    }
    
} else {
    Write-Host "`nNo items found matching '$searchTerm'." -ForegroundColor Red
    Write-Host "Suggestions:" -ForegroundColor Yellow
    Write-Host "- Try different search terms"
    Write-Host "- Check spelling"
    Write-Host "- The item might be in a protected system folder"
}

Write-Host "`nSearch completed!" -ForegroundColor Green
