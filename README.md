# FindByName

A PowerShell script to search for files and folders by name across all drives and create shortcuts to the results.

**Author:** Carlos 'ReSird' Barreiro (BarreiroReSird)

## How to Use

1. Open PowerShell
2. Navigate to the script folder
3. Run the script:
   ```
   .\FindByName.ps1
   ```
4. Enter the name you want to search for when prompted
5. Wait for the search to complete
6. The script will create a folder on your Desktop with shortcuts to all found items

## What It Does

- Searches all available drives (C:, D:, etc.) for files and folders matching your search term
- Shows search results with creation and modification dates
- Creates a folder on your Desktop with shortcuts to all found items
- Skips Windows system folders for faster searching
- Case-insensitive search

## Requirements

- Windows PowerShell
- Administrator rights (recommended for full drive access)

## Example

```
Enter folder/file name to search for (case insensitive): documents
Searching for 'documents' in all drives...
This may take a few minutes...
```

The script will then show all found files/folders and create shortcuts in a folder like:
`Desktop\Search_Results_20240507_112626`
