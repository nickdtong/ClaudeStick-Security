@echo off
chcp 65001 >nul 2>&1

:: ClaudeStick Security Edition NVMe - Launcher
:: This batch file dynamically detects the drive letter

:: Get the directory where THIS batch file is located
:: %~dp0 gives us the path including drive letter (e.g., E:\, F:\, etc.)
set "PORTABLE_ROOT=%~dp0"

:: Build full paths (these are all relative to wherever the USB is mounted)
set "BASH_PATH=%PORTABLE_ROOT%git\bin\bash.exe"
set "SCRIPT_PATH=%PORTABLE_ROOT%start-claude.sh"
set "ICON_PATH=%PORTABLE_ROOT%ClaudeStick.ico"

:: Check if Git Bash exists
if not exist "%BASH_PATH%" (
    color 4F
    echo.
    echo  ============================================================
    echo   ERROR: Portable Git not found!
    echo  ============================================================
    echo.
    echo   Expected: %BASH_PATH%
    echo.
    echo   Please ensure the 'git' folder is present on this drive.
    echo.
    pause
    exit /b 1
)

:: Check if start script exists
if not exist "%SCRIPT_PATH%" (
    color 4F
    echo.
    echo  ============================================================
    echo   ERROR: start-claude.sh not found!
    echo  ============================================================
    echo.
    echo   Expected: %SCRIPT_PATH%
    echo.
    pause
    exit /b 1
)

:: Launch Claude Code through Git Bash running the shell script
:: mintty provides a proper terminal with ANSI support
:: --icon sets the taskbar/window icon
:: --title sets the window title
:: -e runs the bash command
:: --login ensures profile is loaded
:: -i runs the script interactively

if exist "%ICON_PATH%" (
    "%PORTABLE_ROOT%git\usr\bin\mintty.exe" --icon "%ICON_PATH%" --title "ClaudeStick Security Edition" -e "%BASH_PATH%" --login -i "%SCRIPT_PATH%"
) else (
    "%PORTABLE_ROOT%git\usr\bin\mintty.exe" --title "ClaudeStick Security Edition" -e "%BASH_PATH%" --login -i "%SCRIPT_PATH%"
)
