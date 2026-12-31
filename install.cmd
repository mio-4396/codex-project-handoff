@echo off
setlocal
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -NonInteractive -File "%~dp0install.ps1"
if errorlevel 1 (
    echo.
    echo Setup did not finish. See README.md for manual installation.
    pause
    exit /b 1
)
echo.
echo Setup complete. Restart Codex to load the commands.
pause
exit /b 0
