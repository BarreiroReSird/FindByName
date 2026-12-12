REM  FindByName - Batch version (ENG)
REM  Author: Carlos 'ReSird' Barreiro
REM  GitHub: @BarreiroReSird
REM
REM  Search utility for files and folders across all Windows drives.
REM  Creates shortcuts (.lnk) to found items on the Desktop.

@echo off
setlocal enabledelayedexpansion

cls
echo.
echo   ============================================
echo             F I N D B Y N A M E
echo   ============================================
echo   Enhanced File/Folder Search
echo   by Carlos 'ReSird' Barreiro
echo   GitHub: @BarreiroReSird
echo   ============================================
echo.

:askterm
set "searchTerm="
set /p "searchTerm=Enter folder/file name to search for (case insensitive): "
if "%searchTerm%"=="" (
    echo Please enter a valid search term.
    goto askterm
)

echo.
echo Search for '%searchTerm%' on all drives in progress...
echo It can take a few minutes...
echo.

set "timestamp="
for /f "delims=" %%a in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss" 2^>nul') do set "timestamp=%%a"
if "!timestamp!"=="" (
    set "dt="
    for /f "tokens=2 delims==" %%b in ('wmic os get localdatetime /value 2^>nul') do set "dt=%%b"
    if not "!dt!"=="" set "timestamp=!dt:~0,4!!dt:~4,2!!dt:~6,2!_!dt:~8,2!!dt:~10,2!!dt:~12,2!"
)

set "resultsFile=%temp%\fbn_results_%timestamp%.txt"
set "count=0"

if exist "%resultsFile%" del "%resultsFile%"

for %%d in (A B C D E F G H I J K L M N O P Q R S T U V W X Y Z) do call :checkdrive %%d

for /f "usebackq" %%a in (`type "%resultsFile%" 2^>nul ^| find /c /v ""`) do set "count=%%a"

if %count% gtr 200 (
    echo.
    echo WARNING: %count% items were found ^(more than 200^).
    echo Creating that many shortcuts may take a while and clutter the Desktop.
    set "confirm="
    set /p "confirm=Continue? (Y/N): "
    if /i not "!confirm!"=="Y" (
        echo No shortcuts were created ^(operation cancelled by the user^).
        goto :afterMain
    )
)

echo.
if %count% gtr 0 (
    echo === SEARCH RESULTS ===
    echo %count% items were found that match '%searchTerm%':
    echo.

    for /f "usebackq delims=" %%i in ("%resultsFile%") do (
        set "item=%%i"
        if exist "%%i\" (
            echo Folder : %%i
        ) else (
            echo File   : %%i
        )
        echo.
    )

    call :getdesktop
    set "shortcutsFolder=!desktopFolder!\Search_Results_!timestamp!"
    mkdir "!shortcutsFolder!" 2>nul

    echo.
    echo === SHORTCUT CREATION ===
    echo Shortcuts to be created in: !shortcutsFolder!
    echo.

    set "vbsFile=%temp%\fbn_shortcut_%timestamp%.vbs"
    set "counter=0"

    for /f "usebackq delims=" %%i in ("%resultsFile%") do call :makedotlnk "%%i"

    del "!vbsFile!" 2>nul

    set "csvFile=!shortcutsFolder!\results.csv"
    echo "Name","Type","Path" > "!csvFile!"
    for /f "usebackq delims=" %%i in ("%resultsFile%") do (
        if exist "%%i\" (
            set "itype=Folder"
        ) else (
            set "itype=File"
        )
        for %%f in ("%%i") do set "iname=%%~nxf"
        echo "!iname!","!itype!","%%i" >> "!csvFile!"
    )

    echo.
    echo === COMPLETED ===
    echo Total shortcuts created: %count%
    echo Shortcuts folder: !shortcutsFolder!
    echo Results list exported to: !csvFile!
    echo You can now access all found items from the shortcuts folder.
    echo.

    set "openFolder="
    set /p "openFolder=Open shortcuts folder? (Y/N): "
    if /i "!openFolder!"=="Y" explorer "!shortcutsFolder!"

) else (
    echo No items found matching '%searchTerm%'.
    echo Suggestions:
    echo - Try different search terms
    echo - Check spelling
    echo - The item might be in a protected system folder
)

:afterMain
del "%resultsFile%" 2>nul

echo.
echo Search completed!
pause
endlocal
goto :eof

:getdesktop
set "desktopFolder="
for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders" /v Desktop 2^>nul') do set "desktopFolder=%%b"
if defined desktopFolder call set "desktopFolder=%desktopFolder%"
if not defined desktopFolder for /f "tokens=2,*" %%a in ('reg query "HKCU\Software\Microsoft\Windows\CurrentVersion\Explorer\Shell Folders" /v Desktop 2^>nul') do set "desktopFolder=%%b"
if not defined desktopFolder set "desktopFolder=%USERPROFILE%\Desktop"
exit /b

:checkdrive
setlocal
set "drv=%1"
vol %drv%: >nul 2>nul
if errorlevel 1 (
    endlocal
    goto :eof
)
echo Search in %drv%:\ in progress...
dir "%drv%:\*%searchTerm%*" /s /b /a-d 2>nul | findstr /v /i /c:"\Windows\\" /c:"\Program Files\\" /c:"\Program Files (x86)\\" /c:"\ProgramData\\" >> "%resultsFile%" 2>nul
dir "%drv%:\*%searchTerm%*" /s /b /ad 2>nul | findstr /v /i /c:"\Windows\\" /c:"\Program Files\\" /c:"\Program Files (x86)\\" /c:"\ProgramData\\" >> "%resultsFile%" 2>nul
endlocal
goto :eof

:makedotlnk
set /a counter+=1
setlocal
set "itemPath=%~1"
for %%f in ("%~1") do set "itemName=%%~nxf"
set "shortcutName=!itemName!"

if "!shortcutName!"=="" set "shortcutName=item!counter!"

set "dup=0"
set "testPath=!shortcutsFolder!\!shortcutName!.lnk"
:dedupLoop
if exist "!testPath!" (
    set /a dup+=1
    set "testPath=!shortcutsFolder!\!shortcutName!(!dup!).lnk"
    goto dedupLoop
)
if !dup! gtr 0 set "shortcutName=!shortcutName!(!dup!)"

echo Set WshShell = WScript.CreateObject("WScript.Shell") > "!vbsFile!"
echo Set lnk = WshShell.CreateShortcut("!shortcutsFolder!\!shortcutName!.lnk") >> "!vbsFile!"
echo lnk.TargetPath = "!itemPath!" >> "!vbsFile!"
if exist "%~1\" (
    echo lnk.WorkingDirectory = "!itemPath!" >> "!vbsFile!"
) else (
    for %%f in ("%~1") do echo lnk.WorkingDirectory = "%%~dpf" >> "!vbsFile!"
)
echo lnk.Description = "Search result for '%searchTerm%' - !itemPath!" >> "!vbsFile!"
echo lnk.Save >> "!vbsFile!"

cscript //nologo "!vbsFile!" 2>nul
echo Created shortcut: !shortcutName!.lnk
endlocal
goto :eof
