#!/bin/bash

# Basic RAG Microservices Startup Script
# This script helps you get started with the Basic RAG system

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Function to check if Docker is running
check_docker() {
    if ! docker info >/dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker Desktop and try again."
        exit 1
    fi
    print_success "Docker is running"
}

# Function to check if Docker Compose is available
check_docker_compose() {
    if ! command -v docker >/dev/null 2>&1; then
        print_error "Docker Compose is not available. Please install Docker Compose."
        exit 1
    fi
    print_success "Docker Compose is available"
}

# Function to check environment variables
check_environment() {
    if [ -f .env ]; then
        print_success "Environment file (.env) found"
        source .env
    else
        print_warning "No .env file found. Using .env.example as template"
        if [ ! -f .env.example ]; then
            print_error ".env.example file not found. Please check your installation."
            exit 1
        fi
        cp .env.example .env
        print_warning "Please edit .env file with your configuration before continuing"
        echo "At minimum, you need to set NVIDIA_API_KEY"
        echo "Run: export NVIDIA_API_KEY='your-api-key' or edit .env file"
        exit 1
    fi

    if [ -z "$NVIDIA_API_KEY" ] || [ "$NVIDIA_API_KEY" = "nvapi-your-key-here" ]; then
        print_error "NVIDIA_API_KEY is not set or is using the example value"
        echo "Please set your NVIDIA API key:"
        echo "  export NVIDIA_API_KEY='nvapi-your-actual-key'"
        echo "  or edit the .env file"
        echo ""
        echo "Get your API key from: https://build.nvidia.com/"
        exit 1
    fi

    print_success "Environment configuration looks good"
}

# Function to show help
show_help() {
    cat << EOF
Basic RAG Microservices - Startup Script

Usage: $0 [COMMAND] [OPTIONS]

Commands:
    up              Start all services (default)
    down            Stop all services
    restart         Restart all services
    logs            Show service logs
    status          Show service status
    clean           Clean up containers and volumes
    help            Show this help message

Options:
    --build         Force rebuild of containers
    --profile NAME  Use specific profile (milvus, pgvector, local-nim)
    --detach        Run in detached mode (default)
    --follow-logs   Follow logs after startup

Examples:
    $0 up                          # Start with default profile
    $0 up --build                  # Start and rebuild containers
    $0 up --profile local-nim      # Start with local NIM models
    $0 logs                        # Show all service logs
    $0 logs chain-server           # Show specific service logs
    $0 clean                       # Clean up everything

EOF
}

# Function to start services
start_services() {
    local build_flag=""
    local profile_flag=""
    local detach_flag="-d"
    local follow_logs=false

    # Parse options
    while [[ $# -gt 0 ]]; do
        case $1 in
            --build)
                build_flag="--build"
                shift
                ;;
            --profile)
                profile_flag="--profile $2"
                shift 2
                ;;
            --follow-logs)
                follow_logs=true
                shift
                ;;
            --no-detach)
                detach_flag=""
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done

    print_status "Starting Basic RAG Microservices..."
    
    # Build and start containers
    docker compose $profile_flag up $detach_flag $build_flag

    if [ "$?" -eq 0 ]; then
        print_success "Services started successfully!"
        echo ""
        echo "🌐 Access points:"
        echo "  • RAG Playground: http://localhost:8090"
        echo "  • Chain Server API: http://localhost:8081/docs"
        echo "  • Milvus Dashboard: http://localhost:9091"
        echo ""
        echo "📖 Next steps:"
        echo "  1. Open http://localhost:8090 in your browser"
        echo "  2. Upload some documents in the Knowledge Base tab"
        echo "  3. Start chatting in the Converse tab"
        echo ""
        
        if [ "$follow_logs" = true ]; then
            print_status "Following service logs (Ctrl+C to exit)..."
            docker compose logs -f
        else
            echo "💡 To view logs: $0 logs"
            echo "💡 To stop services: $0 down"
        fi
    else
        print_error "Failed to start services"
        exit 1
    fi
}

# Function to stop services
stop_services() {
    print_status "Stopping Basic RAG Microservices..."
    docker compose down
    if [ "$?" -eq 0 ]; then
        print_success "Services stopped successfully!"
    else
        print_error "Failed to stop services"
        exit 1
    fi
}

# Function to restart services
restart_services() {
    print_status "Restarting Basic RAG Microservices..."
    stop_services
    sleep 2
    start_services "$@"
}

# Function to show logs
show_logs() {
    local service="$1"
    if [ -n "$service" ]; then
        print_status "Showing logs for service: $service"
        docker compose logs -f "$service"
    else
        print_status "Showing logs for all services (Ctrl+C to exit)"
        docker compose logs -f
    fi
}

# Function to show status
show_status() {
    print_status "Service Status:"
    docker compose ps
    echo ""
    print_status "Container Health:"
    docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
}

# Function to clean up
clean_up() {
    print_warning "This will remove all containers, volumes, and data!"
    read -p "Are you sure? (y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_status "Cleaning up containers and volumes..."
        docker compose down -v
        docker system prune -f
        print_success "Cleanup completed!"
    else
        print_status "Cleanup cancelled"
    fi
}

# Main script logic
main() {
    local command="${1:-up}"
    
    case $command in
        help|--help|-h)
            show_help
            ;;
        up|start)
            check_docker
            check_docker_compose
            check_environment
            shift
            start_services "$@"
            ;;
        down|stop)
            check_docker
            check_docker_compose
            stop_services
            ;;
        restart)
            check_docker
            check_docker_compose
            check_environment
            shift
            restart_services "$@"
            ;;
        logs)
            check_docker
            shift
            show_logs "$@"
            ;;
        status)
            check_docker
            show_status
            ;;
        clean)
            check_docker
            check_docker_compose
            clean_up
            ;;
        *)
            print_error "Unknown command: $command"
            echo "Use '$0 help' for usage information"
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"
