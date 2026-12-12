REM  FindByName - Versao Batch (PT)
REM  Autor: Carlos 'ReSird' Barreiro
REM  GitHub: @BarreiroReSird
REM
REM  Ferramenta de pesquisa de ficheiros e pastas em todas as unidades do Windows.
REM  Cria atalhos (.lnk) para os itens encontrados no Ambiente de Trabalho.

@echo off
setlocal enabledelayedexpansion

cls
echo.
echo   ============================================
echo             F I N D B Y N A M E
echo   ============================================
echo   Pesquisa de Ficheiros/Pastas
echo   por Carlos 'ReSird' Barreiro
echo   GitHub: @BarreiroReSird
echo   ============================================
echo.

:askterm
set "searchTerm="
set /p "searchTerm=Introduza o nome da pasta/ficheiro a procurar (nao distingue maiusculas): "
if "%searchTerm%"=="" (
    echo Por favor introduza um termo de pesquisa valido.
    goto askterm
)

echo.
echo Pesquisa por '%searchTerm%' em todas as unidades em curso...
echo Pode demorar alguns minutos...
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
    echo ATENCAO: foram encontrados %count% itens ^(mais de 200^).
    echo Criar tantos atalhos pode demorar e encher o Ambiente de Trabalho.
    set "confirm="
    set /p "confirm=Continuar? (S/N): "
    if /i not "!confirm!"=="S" (
        echo Nenhum atalho foi criado ^(operacao cancelada pelo utilizador^).
        goto :afterMain
    )
)

echo.
if %count% gtr 0 (
    echo === RESULTADOS DA PESQUISA ===
    echo Foram encontrados %count% itens que correspondem a '%searchTerm%':
    echo.

    for /f "usebackq delims=" %%i in ("%resultsFile%") do (
        set "item=%%i"
        if exist "%%i\" (
            echo Pasta  : %%i
        ) else (
            echo Ficheiro: %%i
        )
        echo.
    )

    call :getdesktop
    set "shortcutsFolder=!desktopFolder!\Resultados_Pesquisa_!timestamp!"
    mkdir "!shortcutsFolder!" 2>nul

    echo.
    echo === CRIACAO DE ATALHOS ===
    echo Atalhos a criar em: !shortcutsFolder!
    echo.

    set "vbsFile=%temp%\fbn_shortcut_%timestamp%.vbs"
    set "counter=0"

    for /f "usebackq delims=" %%i in ("%resultsFile%") do call :makedotlnk "%%i"

    del "!vbsFile!" 2>nul

    set "csvFile=!shortcutsFolder!\results.csv"
    echo "Nome","Tipo","Caminho" > "!csvFile!"
    for /f "usebackq delims=" %%i in ("%resultsFile%") do (
        if exist "%%i\" (
            set "itype=Pasta"
        ) else (
            set "itype=Ficheiro"
        )
        for %%f in ("%%i") do set "iname=%%~nxf"
        echo "!iname!","!itype!","%%i" >> "!csvFile!"
    )

    echo.
    echo === CONCLUIDO ===
    echo Total de atalhos criados: %count%
    echo Pasta de atalhos: !shortcutsFolder!
    echo Lista de resultados exportada para: !csvFile!
    echo Ja pode aceder a todos os itens encontrados a partir da pasta de atalhos.
    echo.

    set "openFolder="
    set /p "openFolder=Abrir pasta de atalhos? (S/N): "
    if /i "!openFolder!"=="S" explorer "!shortcutsFolder!"

) else (
    echo Nao foram encontrados itens que correspondam a '%searchTerm%'.
    echo Sugestoes:
    echo - Experimente termos de pesquisa diferentes
    echo - Verifique a ortografia
    echo - O item pode estar numa pasta de sistema protegida
)

:afterMain
del "%resultsFile%" 2>nul

echo.
echo Pesquisa concluida!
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
echo Pesquisa em %drv%:\ em curso...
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
echo lnk.Description = "Resultado da pesquisa por '%searchTerm%' - !itemPath!" >> "!vbsFile!"
echo lnk.Save >> "!vbsFile!"

cscript //nologo "!vbsFile!" 2>nul
echo Atalho criado: !shortcutName!.lnk
endlocal
goto :eof
