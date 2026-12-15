@echo off
chcp 65001 >nul
set PYTHONIOENCODING=utf-8
"%~dp0.araclar\yt\Scripts\python.exe" "%~dp0araclar\telefon_win.py" %*
pause
