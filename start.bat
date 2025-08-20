@echo off
setlocal enabledelayedexpansion

:: Basic RAG Microservices Startup Script for Windows
:: This script helps you get started with the Basic RAG system

title Basic RAG Microservices

:: Function to print colored output (Windows CMD limitation - basic output only)
:print_status
echo [INFO] %~1
exit /b

:print_success
echo [SUCCESS] %~1
exit /b

:print_warning
echo [WARNING] %~1
exit /b

:print_error
echo [ERROR] %~1
exit /b

:: Function to check if Docker is running
:check_docker
docker info >nul 2>&1
if errorlevel 1 (
    call :print_error "Docker is not running. Please start Docker Desktop and try again."
    exit /b 1
)
call :print_success "Docker is running"
exit /b 0

:: Function to check if Docker Compose is available
:check_docker_compose
docker compose version >nul 2>&1
if errorlevel 1 (
    call :print_error "Docker Compose is not available. Please install Docker Compose."
    exit /b 1
)
call :print_success "Docker Compose is available"
exit /b 0

:: Function to check environment variables
:check_environment
if exist .env (
    call :print_success "Environment file (.env) found"
) else (
    call :print_warning "No .env file found. Using .env.example as template"
    if not exist .env.example (
        call :print_error ".env.example file not found. Please check your installation."
        exit /b 1
    )
    copy .env.example .env >nul
    call :print_warning "Please edit .env file with your configuration before continuing"
    echo At minimum, you need to set NVIDIA_API_KEY
    echo Run: set NVIDIA_API_KEY=your-api-key or edit .env file
    pause
    exit /b 1
)

:: Read .env file (basic implementation)
if "%NVIDIA_API_KEY%"=="" (
    call :print_error "NVIDIA_API_KEY is not set"
    echo Please set your NVIDIA API key:
    echo   set NVIDIA_API_KEY=nvapi-your-actual-key
    echo   or edit the .env file
    echo.
    echo Get your API key from: https://build.nvidia.com/
    pause
    exit /b 1
)

call :print_success "Environment configuration looks good"
exit /b 0

:: Function to show help
:show_help
echo Basic RAG Microservices - Startup Script for Windows
echo.
echo Usage: %~nx0 [COMMAND] [OPTIONS]
echo.
echo Commands:
echo     up              Start all services (default)
echo     down            Stop all services
echo     restart         Restart all services
echo     logs            Show service logs
echo     status          Show service status
echo     clean           Clean up containers and volumes
echo     help            Show this help message
echo.
echo Options:
echo     --build         Force rebuild of containers
echo     --profile NAME  Use specific profile (milvus, pgvector, local-nim)
echo.
echo Examples:
echo     %~nx0 up                          # Start with default profile
echo     %~nx0 up --build                  # Start and rebuild containers
echo     %~nx0 up --profile local-nim      # Start with local NIM models
echo     %~nx0 logs                        # Show all service logs
echo     %~nx0 clean                       # Clean up everything
echo.
exit /b 0

:: Function to start services
:start_services
set build_flag=
set profile_flag=
set detach_flag=-d

:: Parse options (basic implementation)
:parse_args
if "%~1"=="--build" (
    set build_flag=--build
    shift
    goto parse_args
)
if "%~1"=="--profile" (
    set profile_flag=--profile %~2
    shift
    shift
    goto parse_args
)

call :print_status "Starting Basic RAG Microservices..."

:: Build and start containers
docker compose %profile_flag% up %detach_flag% %build_flag%

if errorlevel 1 (
    call :print_error "Failed to start services"
    pause
    exit /b 1
)

call :print_success "Services started successfully!"
echo.
echo 🌐 Access points:
echo   • RAG Playground: http://localhost:8090
echo   • Chain Server API: http://localhost:8081/docs
echo   • Milvus Dashboard: http://localhost:9091
echo.
echo 📖 Next steps:
echo   1. Open http://localhost:8090 in your browser
echo   2. Upload some documents in the Knowledge Base tab
echo   3. Start chatting in the Converse tab
echo.
echo 💡 To view logs: %~nx0 logs
echo 💡 To stop services: %~nx0 down
pause
exit /b 0

:: Function to stop services
:stop_services
call :print_status "Stopping Basic RAG Microservices..."
docker compose down
if errorlevel 1 (
    call :print_error "Failed to stop services"
    pause
    exit /b 1
)
call :print_success "Services stopped successfully!"
pause
exit /b 0

:: Function to restart services
:restart_services
call :print_status "Restarting Basic RAG Microservices..."
call :stop_services
timeout /t 3 >nul
call :start_services %*
exit /b 0

:: Function to show logs
:show_logs
if "%~1"=="" (
    call :print_status "Showing logs for all services (Ctrl+C to exit)"
    docker compose logs -f
) else (
    call :print_status "Showing logs for service: %~1"
    docker compose logs -f %~1
)
exit /b 0

:: Function to show status
:show_status
call :print_status "Service Status:"
docker compose ps
echo.
call :print_status "Container Health:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
pause
exit /b 0

:: Function to clean up
:clean_up
call :print_warning "This will remove all containers, volumes, and data!"
set /p confirm=Are you sure? (y/N): 
if /i "!confirm!"=="y" (
    call :print_status "Cleaning up containers and volumes..."
    docker compose down -v
    docker system prune -f
    call :print_success "Cleanup completed!"
) else (
    call :print_status "Cleanup cancelled"
)
pause
exit /b 0

:: Main script logic
:main
set command=%~1
if "%command%"=="" set command=up

if "%command%"=="help" goto help
if "%command%"=="--help" goto help
if "%command%"=="-h" goto help
if "%command%"=="up" goto up
if "%command%"=="start" goto up
if "%command%"=="down" goto down
if "%command%"=="stop" goto down
if "%command%"=="restart" goto restart
if "%command%"=="logs" goto logs
if "%command%"=="status" goto status
if "%command%"=="clean" goto clean

call :print_error "Unknown command: %command%"
echo Use '%~nx0 help' for usage information
pause
exit /b 1

:help
call :show_help
exit /b 0

:up
call :check_docker
if errorlevel 1 exit /b 1
call :check_docker_compose
if errorlevel 1 exit /b 1
call :check_environment
if errorlevel 1 exit /b 1
shift
call :start_services %*
exit /b 0

:down
call :check_docker
if errorlevel 1 exit /b 1
call :check_docker_compose
if errorlevel 1 exit /b 1
call :stop_services
exit /b 0

:restart
call :check_docker
if errorlevel 1 exit /b 1
call :check_docker_compose
if errorlevel 1 exit /b 1
call :check_environment
if errorlevel 1 exit /b 1
shift
call :restart_services %*
exit /b 0

:logs
call :check_docker
if errorlevel 1 exit /b 1
shift
call :show_logs %*
exit /b 0

:status
call :check_docker
if errorlevel 1 exit /b 1
call :show_status
exit /b 0

:clean
call :check_docker
if errorlevel 1 exit /b 1
call :check_docker_compose
if errorlevel 1 exit /b 1
call :clean_up
exit /b 0

:: Entry point
call :main %*
