@echo off
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0gorev-onar.ps1"
echo.
echo Bitti. Yedek arka planda aliniyor; 1-2 dakika sonra Yedekler klasorune bakabilirsiniz.
pause
