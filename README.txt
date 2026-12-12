FindByName
=========

A utility to search for files and folders by name across all
Windows drives and create shortcuts to the results.

Author : Carlos 'ReSird' Barreiro
GitHub: @BarreiroReSird

If you received this project from a third party (for example, by
pen drive or email), the original and updated version of this
project can be found at the GitHub profile @BarreiroReSird.

Important note about administrator permissions:
All 4 variants of the tool (PowerShell ENG, PowerShell PT, Batch ENG
and Batch PT) work without administrator permissions for regular
search. However, some protected system folders and folders from
other users on the same PC can only be accessed with administrator
permissions. To get 100% results across the entire disk, run the
script or .bat file with a right-click and then choose "Run as
administrator".


WHICH FILE TO USE DEPENDING ON YOUR OPERATING SYSTEM
=====================================================

- Recommended for everyone: double-click FindByName.bat at the
  project root. The launcher shows a menu to choose Portuguese or
  English and runs the most suitable variant automatically.

- If you have Windows 11, use ENG/PowerShell/FindByName.ps1

- If you have Windows 10, use ENG/PowerShell/FindByName.ps1

- If you have Windows 8 or 8.1, use ENG/PowerShell/FindByName.ps1

- If you have Windows 7 (with SP1 and WMF 3.0 or newer), use
  ENG/PowerShell/FindByName.ps1. Without WMF 3.0, use
  ENG/Batch/FindByName.bat

- If you have Windows Vista, use ENG/Batch/FindByName.bat

- If you have Windows XP, use ENG/Batch/FindByName.bat.
  Do not use the PowerShell version, Windows XP ships with a
very old PowerShell version that does not guarantee
all features work.

- If you have Windows Server 2003 or 2008, use
  ENG/Batch/FindByName.bat

- If you have Windows 2000 or older, you can try the Batch
  version, but it has not been tested. Some features such as
  shortcut creation through VBS may not exist.

- If you have Linux (any distribution), a file for it has not
  been developed yet. You can open an issue on the GitHub
  profile @BarreiroReSird to request support.

- If you have macOS, a file for it has not been developed yet.
  You can open an issue on the GitHub profile @BarreiroReSird
  to request support.

- If you have FreeBSD or another Unix-like system, a file for
  it has not been developed yet.


PROJECT STRUCTURE
=================

The project contains two versions of the tool, each with two
languages. The folder structure is as follows:

FindByName/
|-- FindByName.bat              (Root launcher: Portuguese/English menu)
|-- PT/
|   |-- PowerShell/
|   |   |-- FindByName.ps1      (PowerShell version, Portuguese language)
|   |-- Batch/
|       |-- FindByName.bat      (Batch version, Portuguese language)
|-- ENG/
|   |-- PowerShell/
|   |   |-- FindByName.ps1      (PowerShell version, English language)
|   |-- Batch/
|       |-- FindByName.bat      (Batch version, English language)
|-- assets/                     (Banner and demo images)
|-- README.md                   (Full documentation in English)
|-- README.pt.md                (Full documentation in Portuguese)
|-- COMECE-AQUI.md              (Beginner guide in Portuguese)
|-- DESIGN.md                   (Detailed technical documentation)
|-- CONTRIBUTING.md             (How to contribute)
|-- SECURITY.md                 (Security policy)
|-- CHANGELOG.md                (Version history)
|-- CODE_OF_CONDUCT.md          (Community rules)
|-- LICENSE
|-- README.txt                  (This file, in English)
|-- LEIAME.txt                  (Equivalent file in Portuguese)


AVAILABLE VARIANTS
==================

There are two technical variants of the same tool, to match
different Windows systems.


PowerShell Variant (.ps1)
-------------------------

Recommended for Windows 7 (with WMF 3.0 or newer), Windows 8,
Windows 10 and Windows 11. It is the most complete version.

Specific points of this variant:
- Shows creation date and modification date of each found item
- Has coloured output for better readability
- Creates shortcuts directly through PowerShell without extra
  temporary files


Batch Variant (.bat)
--------------------

Recommended for older systems where PowerShell is not available or
not updated, such as Windows XP.

Specific points of this variant:
- Uses only native DOS tools: dir, findstr, find
- Creates shortcuts through a temporary VBS file (pure batch cannot
  create .lnk files)
- Does not show creation and modification dates
- At the end the window stays paused so the user can read the results


HOW TO USE
==========


Quick start (recommended)
-------------------------

The simplest way to use the tool is to double-click the
FindByName.bat file at the project root:

1. A menu appears with [1] Portugues, [2] English and [0] Sair
   (Exit).
2. Pick 1 for Portuguese or 2 for English.
3. The launcher automatically runs the PowerShell variant
   (the execution policy is bypassed) or, if PowerShell is not
   available, the Batch variant.


PowerShell (.ps1)
-----------------

1. Open PowerShell

2. Navigate to the folder where the script is located.
   Example for the ENG version:
     cd C:\path\to\FindByName\ENG\PowerShell

3. Run the script:
     .\FindByName.ps1

   Note: if you get an error about script execution policy,
   try this first:
     Set-ExecutionPolicy -Scope Process Bypass
   This change applies only to the current PowerShell window and
   closes when the window closes.

4. When prompted, type the name you want to search for and
   press Enter.

5. The search runs on all drives. On large disks it can take a
   few minutes.

6. When finished, the script creates a folder on the Desktop with
   shortcuts to all found items.

7. At the end it asks if you want to open the shortcuts folder.
   Press Y to open or N to close.


Batch (.bat)
------------

1. Open Command Prompt (cmd.exe)

2. Navigate to the folder where the .bat file is located

3. Run the file and type its name:
     FindByName.bat

   Alternatively, you can double-click the file directly in
   Windows Explorer.

4. When prompted, type the name you want to search for and
   press Enter.

5. The search runs on all drive letters from A to Z.

6. When finished, the script creates a folder on the Desktop with
   shortcuts to all found items.

7. At the end it asks if you want to open the shortcuts folder.
   Press Y to open or N to close.

8. The window stays paused. Press any key to close.


WHAT THE TOOL DOES
==================

- Goes through all available storage drives (C:, D:, E:, etc.)
- Looks for files and folders whose name contains the search term
- The search is case insensitive
- Skips Windows system folders to be faster:
    \Windows\
    \Program Files\
    \Program Files (x86)\
    \ProgramData\
- The search term is treated as literal text: characters such as
  * ? [ ] are searched as normal characters and do not act as
   wildcards, which avoids unexpected results
- Before it creates shortcuts, if more than 200 items are found, it
   warns and asks for confirmation (Y/N) before it continues. This
   avoids the creation of thousands of shortcuts by accident
- Shows the results found on screen
- Creates a folder on the Desktop named
  Search_Results_YYYYMMDD_HHMMSS       (ENG version)
  or
  Resultados_Pesquisa_AAAAMMDD_HHMMSS  (PT version)
- Inside that folder, creates a shortcut (.lnk) for each found item
- Also exports the full results list to results.csv inside that
   folder (Name, Type and Path columns), ready to open in Excel
- If items share the same name, a number in parentheses is added
   to avoid any overwrite:
  Documents(1).lnk, Documents(2).lnk, etc.
- At the end, asks if the user wants to open the shortcuts folder


REQUIREMENTS
============

For the PowerShell variant
--------------------------
- Windows with PowerShell 3.0 or newer (Windows 7 SP1 requires WMF 3.0
  or newer)
- Administrator rights recommended to access all folders without
  restrictions


For the Batch variant
---------------------
- Any Windows version with Command Prompt (includes Windows XP)
- Windows Script Host enabled (comes by default on all Windows
  versions). Needed for shortcut creation.
- The date and time are obtained first through PowerShell
  (Get-Date). If PowerShell is not available, the script tries the
  wmic command as a fallback. On very minimal installations of
  Windows XP Home neither may exist; if that is the case, the
  results folder will be without the timestamp, but the rest of
  the script works normally.


USAGE EXAMPLE (ENG VERSION)
===========================

When the script starts, this screen appears:

  ============================================
            F I N D B Y N A M E
  ============================================
  Enhanced File/Folder Search
  by Carlos 'ReSird' Barreiro
  ============================================

Enter folder/file name to search for (case insensitive): _

If we type "documents" and press Enter, the search starts:

Search for 'documents' on all drives in progress...
It can take a few minutes...

Search in C:\ in progress...
Search in D:\ in progress...

After the results are found:

=== SEARCH RESULTS ===
3 items were found that match 'documents':

Folder : C:\Users\Carlos\Documents
File   : D:\Work\documents_contract.pdf
Folder : D:\Backup\documents_2024

=== SHORTCUT CREATION ===
Shortcuts to be created in: C:\Users\Carlos\Desktop\Search_Results_20260923_190512

Created shortcut: Documents.lnk
Created shortcut: documents_contract.pdf.lnk
Created shortcut: documents_2024.lnk

=== COMPLETED ===
Total shortcuts created: 3
Shortcuts folder: C:\Users\Carlos\Desktop\Search_Results_20260923_190512
You can now access all found items from the shortcuts folder.

Open shortcuts folder? (Y/N): _


IMPORTANT NOTES
===============

Permissions
-----------
Some system folders are protected and cannot be read without
administrator rights. The script skips those folders instead of
stopping with an error. If you need to search all folders, run the
script as administrator.


Network drives and USB
----------------------
The script goes through all available drive letters, such as
mapped network drives and USB pen drives connected at the time.


Excluded system folders
-----------------------
The search does not enter \Windows\, \Program Files\ and similar.
There are two reasons for this: first it makes the search much
faster, second results from those folders are rarely useful for a
regular user. If you really need to search inside those folders,
you have to edit the script and remove the lines that do the
exclusion.


Long shortcut names
-------------------
If a file name is longer than 50 characters, the shortcut name is
shortened with ellipsis at the end. This is done to stay within
the 260 character limit of the full Windows path.


Name deduplication
------------------
If two results have the same name (for example, two files called
photo.jpg in different folders), the shortcuts get a number:
photo.jpg.lnk, photo.jpg(1).lnk, etc. No result is lost.


TECHNICAL DOCUMENTATION
=======================

For a detailed explanation of each command, function and design
decision, see the DESIGN.md file at the project root.
