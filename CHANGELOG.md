# Changelog

All notable changes to the Basic RAG Microservices will be documented in this file.

## [1.0.0] - 2025-08-20

### Added
- **Complete microservices restructuring** of basic RAG example from NVIDIA GenerativeAI Examples
- **Modular service architecture** with independent containers for each component
- **Chain Server Service** - Core RAG logic with FastAPI backend
- **RAG Playground Service** - Web UI with default and speech modes
- **Vector Database Service** - Milvus, etcd, and MinIO configuration
- **Optional NIM Services** - Local LLM and embedding model deployment
- **Comprehensive documentation** for each service
- **Environment configuration** with .env.example template
- **Startup scripts** for both Linux/macOS (start.sh) and Windows (start.bat)
- **Docker Compose orchestration** with service profiles
- **Health checks** for all critical services
- **Volume management** for data persistence
- **Network isolation** with custom Docker networks

### Changed
- **Import paths updated** from RAG.src.chain_server.* to local imports
- **Dockerfile optimization** for microservices architecture
- **Configuration externalized** to environment variables
- **Service dependencies** properly defined with health checks
- **Build context** adjusted for self-contained services

### Features
- **Multiple deployment profiles**:
  - Default: Milvus + NVIDIA API endpoints
  - local-nim: Local NIM models for inference and embeddings
  - pgvector: PostgreSQL with vector extension
  - nemo-retriever: Enhanced retrieval capabilities

### Documentation
- **Service-specific READMEs** with detailed configuration and usage
- **API documentation** for chain server endpoints
- **Development guides** for extending and customizing services
- **Troubleshooting guides** for common issues
- **Performance tuning** recommendations
- **Security considerations** and best practices

### Infrastructure
- **Horizontal scaling** support for chain server
- **Load balancing** ready architecture
- **Monitoring integration** with OpenTelemetry
- **Backup and recovery** procedures documented
- **Development environment** setup instructions

### Breaking Changes
- **File structure completely reorganized** into microservices
- **Import paths changed** from nested RAG structure to flat service structure
- **Configuration method changed** from YAML to environment variables
- **Docker build context** changed from repository root to service directories

### Migration Guide
For users migrating from the original basic_rag/langchain example:

1. **Environment Setup**:
   ```bash
   cp .env.example .env
   # Edit .env with your NVIDIA_API_KEY and other settings
   ```

2. **Service Startup**:
   ```bash
   # Old way
   cd RAG/examples/basic_rag/langchain
   docker compose up -d --build

   # New way
   cd basic_rag_microservices
   ./start.sh up --build
   ```

3. **Configuration Changes**:
   - Prompt templates now in `/prompt.yaml` at root level
   - Environment variables centralized in `.env` file
   - Service-specific configuration in individual README files

4. **API Endpoints** (unchanged):
   - RAG Playground: http://localhost:8090
   - Chain Server API: http://localhost:8081/docs
   - Milvus: http://localhost:19530

### Dependencies
- Docker >= 20.10
- Docker Compose >= 2.0
- NVIDIA API key for LLM and embedding services
- Optional: NVIDIA GPU for local NIM deployment

### Supported Platforms
- Linux (Ubuntu 20.04+, RHEL 8+, etc.)
- macOS (Intel and Apple Silicon)
- Windows 10/11 with WSL2 and Docker Desktop

### Known Issues
- None at this time

### Security
- Environment variable isolation for sensitive configuration
- Network segmentation with Docker networks
- Optional TLS encryption for vector database
- Container user permissions properly configured

---

## Future Releases

### Planned Features
- Kubernetes deployment manifests
- Helm charts for easy deployment
- Additional vector database backends
- Enhanced monitoring dashboards
- Auto-scaling configurations
- CI/CD pipeline templates
