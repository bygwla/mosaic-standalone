@echo off
cd /d "%~dp0"
title Mosaic Tool

echo.
echo   Starting mosaic tool...
echo.

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1" 8000

echo.
echo   Server stopped.
pause
