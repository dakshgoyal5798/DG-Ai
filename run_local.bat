@echo off
echo ==============================================
echo DG AI System - Local Startup Script
echo ==============================================

echo [1/2] Starting Spring Boot Backend...
cd backend
start cmd /k "mvnw.cmd spring-boot:run"
cd ..

echo [2/2] Starting React Frontend...
start "DG AI Frontend" /d "%~dp0frontend" cmd /k "call start_frontend.bat"

echo ==============================================
echo Applications are starting in separate windows.
echo Ensure PostgreSQL is running locally on port 5432.
echo ==============================================
