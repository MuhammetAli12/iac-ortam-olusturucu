@echo off
title IaC Ortam Olusturucu
cd /d "%~dp0"
echo Docker kontrol ediliyor...
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo Docker Desktop baslatiliyor, lutfen 15 saniye bekleyin...
    start "" "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    timeout /t 15 /nobreak >nul
)
echo Arayuz aciliyor: http://localhost:8501
streamlit run app.py
pause
