@echo off
setlocal EnableExtensions
title FurryFox Setup

set "HERE=%~dp0"
set "INSTALLER=%HERE%Firefox-161.0.1-ru-win64.exe"
set "ICONS_SRC=%HERE%icons"
set "APP=%LOCALAPPDATA%\FurryFox"
set "ICON_DIR=%APP%\icons"
set "FFDIR=%ProgramFiles%\Mozilla Firefox"
set "FF=%FFDIR%\firefox.exe"
set "FFP=%FFDIR%\private_browsing.exe"

echo.
echo   ==========================================
echo        FurryFox - ustanovka brauzera
echo   ==========================================
echo.

if not exist "%INSTALLER%" goto :no_installer

set "NEED_INSTALL=0"
if not exist "%FF%" set "NEED_INSTALL=1"
if not exist "%FFP%" set "NEED_INSTALL=1"

if "%NEED_INSTALL%"=="0" (
    echo   [1/3] Firefox uzhe ustanovlen - propuskaem.
) else (
    echo   [1/3] Ustanavlivaem Firefox, podozhdite...
    start /wait "" "%INSTALLER%" /S
    if not exist "%FF%" (
        echo   [1/3] Tihaya ustanovka ne udalas, zapuskaem master...
        start /wait "" "%INSTALLER%"
    )
    if not exist "%FF%" goto :install_failed
    echo   [1/3] Firefox ustanovlen.
)

rem -- keep the icons in a permanent place so shortcuts survive folder cleanup
if not exist "%ICON_DIR%" mkdir "%ICON_DIR%"
if exist "%ICONS_SRC%\furryfox.ico" copy /y "%ICONS_SRC%\furryfox.ico" "%ICON_DIR%\furryfox.ico" >nul 2>&1
if exist "%ICONS_SRC%\furryfox-incognito.ico" copy /y "%ICONS_SRC%\furryfox-incognito.ico" "%ICON_DIR%\furryfox-incognito.ico" >nul 2>&1

echo   [2/3] Sozdaem yarlyki...

set "ICON1=%FF%,0"
set "ICON2=%FFP%,0"
if exist "%ICON_DIR%\furryfox.ico" set "ICON1=%ICON_DIR%\furryfox.ico"
if exist "%ICON_DIR%\furryfox-incognito.ico" set "ICON2=%ICON_DIR%\furryfox-incognito.ico"

set "DESKTOP=%USERPROFILE%\Desktop"
set "STARTMENU=%APPDATA%\Microsoft\Windows\Start Menu\Programs\FurryFox"
if not exist "%STARTMENU%" mkdir "%STARTMENU%"

set "PS1=%TEMP%\ff_shortcut.ps1"
del "%PS1%" >nul 2>&1
echo param([string]$lnk, [string]$target, [string]$icon, [string]$desc)> "%PS1%"
echo $ws = New-Object -ComObject WScript.Shell>> "%PS1%"
echo $sc = $ws.CreateShortcut($lnk)>> "%PS1%"
echo $sc.TargetPath = $target>> "%PS1%"
echo $sc.IconLocation = "$icon,0">> "%PS1%"
echo $sc.WorkingDirectory = Split-Path $target>> "%PS1%"
echo $sc.Description = $desc>> "%PS1%"
echo $sc.Save()>> "%PS1%"

powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -lnk "%DESKTOP%\FurryFox.lnk" -target "%FF%" -icon "%ICON1%" -desc "FurryFox"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -lnk "%DESKTOP%\FurryFox Incognito.lnk" -target "%FFP%" -icon "%ICON2%" -desc "FurryFox Incognito"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -lnk "%STARTMENU%\FurryFox.lnk" -target "%FF%" -icon "%ICON1%" -desc "FurryFox"
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%" -lnk "%STARTMENU%\FurryFox Incognito.lnk" -target "%FFP%" -icon "%ICON2%" -desc "FurryFox Incognito"
del "%PS1%" >nul 2>&1

if not exist "%DESKTOP%\FurryFox.lnk" goto :shortcut_failed
echo   [2/3] Yarlyki sozdany: FurryFox i FurryFox Incognito.

echo   [3/3] Obnovlyaem znachki...
powershell -NoProfile -Command "try { $s = Add-Type -PassThru -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class SHC { [DllImport(\"shell32.dll\")] public static extern void SHChangeNotify(int e,int f,IntPtr a,IntPtr b); public static void Go(){ SHChangeNotify(0x08000000,0,IntPtr.Zero,IntPtr.Zero);} }'; [SHC]::Go() } catch {}" >nul 2>&1

echo.
echo   ==========================================
echo        Gotovo! Brauzer ustanovlen.
echo   ==========================================
echo.
echo   Na rabochem stole:
echo     - FurryFox            (obychnyy brauzer)
echo     - FurryFox Incognito  (privatnyy rezhim)
echo.
echo   Brauzer osnovan na Mozilla Firefox (otkrytyy iskhodnyy kod).
echo.
echo   Moshno udalit etu papku - yarlyki prodolzhat rabotat.
echo.
echo   Otkryt FurryFox seychas? (Y/N)
choice /c YN /n >nul
if errorlevel 2 goto :done
start "" "%FF%"
goto :done

:no_installer
echo   [OSHIBKA] Ne nayden ustanovshchik Firefox.
echo   Fayl Firefox-161.0.1-ru-win64.exe dolzhen lezhat ryadom s etim skriptom.
goto :pause_exit

:install_failed
echo   [OSHIBKA] Firefox ne ustanovilsya.
echo   Poprobuyte zapustit ustanovshchik vruchnuyu.
goto :pause_exit

:shortcut_failed
echo   [OSHIBKA] Ne udalos sozdat yarlyki.
echo   Poprobuyte zapustit etot fayl ot imeni administratora.
goto :pause_exit

:pause_exit
echo.
pause
endlocal
exit /b 1

:done
endlocal
exit /b 0
