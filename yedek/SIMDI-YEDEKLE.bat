@echo off
chcp 65001 >nul
echo Yedek aliniyor, lutfen bekleyin...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0yedek.ps1"
set SONUC=%ERRORLEVEL%
echo.
powershell.exe -NoProfile -Command "Get-Content -Encoding UTF8 -Path '%~dp0Yedekler\yedek-gunlugu.txt' -Tail 1"
echo.
if not "%SONUC%"=="0" (
  echo YEDEK ALINAMADI. Yukaridaki hata mesajini kontrol edin.
  pause
)
explorer "%~dp0Yedekler"
