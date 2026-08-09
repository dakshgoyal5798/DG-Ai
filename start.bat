@echo off
echo ==============================================
echo DG AI System - Startup Script
echo ==============================================

echo Checking for Docker...
docker --version >nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Docker is not installed or not running.
    echo Please install Docker Desktop and try again.
    pause
    exit /b 1
)

echo Starting Docker containers (PostgreSQL, Backend, Frontend)...
docker-compose up --build
