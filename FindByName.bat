REM  FindByName - Root launcher (bilingual)
REM  Author: Carlos 'ReSird' Barreiro
REM  GitHub: @BarreiroReSird
REM
REM  Entry point for the whole project. Shows a language menu, then runs
REM  the matching PowerShell variant. Falls back to the Batch variant if
REM  PowerShell is missing or older than 3.0. The -ExecutionPolicy Bypass
REM  flag avoids the script execution policy error.

@echo off
setlocal
title FindByName

:menu
cls
echo.
echo   ============================================
echo             F I N D B Y N A M E
echo   ============================================
echo.
echo   Escolha o idioma  /  Choose your language:
echo.
echo     [1] Portugues
echo     [2] English
echo     [0] Sair / Exit
echo.
set "lang="
set /p "lang=  Opcao / Option: "

if "%lang%"=="1" goto runPT
if "%lang%"=="2" goto runENG
if "%lang%"=="0" goto bye
goto menu

:runPT
set "ps1=%~dp0PT\PowerShell\FindByName.ps1"
set "bat=%~dp0PT\Batch\FindByName.bat"
goto run

:runENG
set "ps1=%~dp0ENG\PowerShell\FindByName.ps1"
set "bat=%~dp0ENG\Batch\FindByName.bat"
goto run

:run
cls
set "psMajor="
for /f "usebackq delims=" %%v in (`powershell -NoProfile -Command "$PSVersionTable.PSVersion.Major" 2^>nul`) do set "psMajor=%%v"
if not defined psMajor goto runBatch
if %psMajor% LSS 3 goto runBatch
powershell -NoProfile -ExecutionPolicy Bypass -File "%ps1%"
echo.
pause
goto bye

:runBatch
call "%bat%"
goto bye

:bye
endlocal
goto :eof
