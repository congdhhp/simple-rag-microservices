# Basic RAG Microservices

This is a microservices-based implementation of the basic RAG (Retrieval-Augmented Generation) system using LangChain, extracted and restructured from the NVIDIA GenerativeAI Examples.

## Architecture

The system is decomposed into the following microservices:

```
basic_rag_microservices/
├── docker-compose.yaml           # Main orchestration file
├── prompt.yaml                   # Shared prompt templates
├── README.md                     # This file
└── services/
    ├── chain-server/             # Core RAG logic service
    │   ├── Dockerfile
    │   ├── chains.py             # RAG implementation
    │   ├── server.py             # FastAPI server
    │   ├── base.py               # Base interfaces
    │   ├── utils.py              # Utility functions
    │   ├── requirements.txt
    │   └── ...
    ├── rag-playground/           # Web UI service
    │   ├── Dockerfile
    │   ├── default/              # Default UI mode
    │   ├── speech/               # Speech-enabled UI
    │   └── requirements.txt
    └── vector-db/                # Vector database services
        ├── docker-compose-vectordb.yaml    # Milvus configuration
        └── docker-compose-nim-ms.yaml      # NIM microservices
```

## Services

### 1. Chain Server
- **Port**: 8081
- **Purpose**: Core RAG logic, document ingestion, and response generation
- **Technology**: FastAPI, LangChain
- **APIs**: `/generate`, `/documents`, `/search`

### 2. RAG Playground
- **Port**: 8090
- **Purpose**: Web-based user interface for interacting with RAG system
- **Technology**: Next.js, React, Streamlit backend
- **Features**: Document upload, chat interface, knowledge base management

### 3. Vector Database
- **Milvus**: Port 19530
- **MinIO**: Ports 9010, 9011
- **etcd**: Port 2379
- **Purpose**: Vector storage, similarity search, metadata management

### 4. Optional NIM Services
- **LLM Inference**: Port 8000 (local LLM deployment)
- **Embeddings**: Port 9080 (local embedding model)

## Prerequisites

1. **Docker & Docker Compose**
2. **NVIDIA API Key** (if using NVIDIA API endpoints)
3. **NVIDIA GPU** (optional, for local NIM services)

## Quick Start

1. **Set up environment**:
   ```bash
   export NVIDIA_API_KEY="nvapi-<your-key>"
   ```

2. **Start the services**:
   ```bash
   cd basic_rag_microservices
   docker compose up -d --build
   ```

3. **Access the application**:
   - Web UI: http://localhost:8090
   - API Docs: http://localhost:8081/docs

4. **Upload documents and start chatting**!

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `NVIDIA_API_KEY` | - | NVIDIA API key for LLM/embedding services |
| `APP_LLM_MODELNAME` | meta/llama3-70b-instruct | LLM model name |
| `APP_EMBEDDINGS_MODELNAME` | nvidia/nv-embedqa-e5-v5 | Embedding model name |
| `APP_TEXTSPLITTER_CHUNKSIZE` | 506 | Text chunk size |
| `APP_TEXTSPLITTER_CHUNKOVERLAP` | 200 | Text chunk overlap |
| `APP_RETRIEVER_TOPK` | 4 | Number of retrieved documents |
| `APP_RETRIEVER_SCORETHRESHOLD` | 0.25 | Similarity threshold |
| `COLLECTION_NAME` | nvidia_api_catalog | Vector collection name |

### Model Options

- **LLM Models**: Any NVIDIA API Catalog model or local NIM
- **Embedding Models**: NVIDIA embedding models or local alternatives  
- **Vector Databases**: Milvus (default), PostgreSQL with pgvector

## Development

### Adding Custom Chains

1. Extend the `BaseExample` class in `services/chain-server/base.py`
2. Implement required methods: `llm_chain`, `rag_chain`, `ingest_docs`
3. Update the import in `server.py`

### Modifying UI

The playground supports two modes:
- **Default**: Standard chat interface
- **Speech**: Voice-enabled interface with ASR/TTS

### API Integration

The chain server exposes REST APIs for external integration:

```python
import requests

# Generate response
response = requests.post("http://localhost:8081/generate", json={
    "messages": [{"role": "user", "content": "What is RAG?"}],
    "use_knowledge_base": True
})

# Upload document
files = {"file": open("document.pdf", "rb")}
requests.post("http://localhost:8081/documents", files=files)
```

## Service Dependencies

```mermaid
graph TD
    A[RAG Playground] --> B[Chain Server]
    B --> C[Milvus Vector DB]
    C --> D[etcd]
    C --> E[MinIO]
    B --> F[NVIDIA API/Local NIM]
```

## Troubleshooting

### Common Issues

1. **Vector DB Connection**: Ensure Milvus is healthy before chain-server starts
2. **API Key**: Verify NVIDIA_API_KEY is correctly set
3. **Memory**: Increase Docker memory if containers crash
4. **Ports**: Ensure ports 8081, 8090, 19530 are available

### Logs

```bash
# View all service logs
docker compose logs -f

# View specific service logs
docker compose logs -f chain-server
docker compose logs -f rag-playground
```

## Scaling & Production

### Horizontal Scaling
- Scale chain-server: `docker compose up -d --scale chain-server=3`
- Load balancer: Add nginx/traefik for chain-server replicas
- Database: Use managed Milvus or distributed setup

### Performance Tuning
- Adjust chunk size/overlap for your document types
- Tune similarity thresholds based on use case
- Consider GPU acceleration for local embeddings

### Monitoring
- Enable OpenTelemetry tracing: `ENABLE_TRACING=true`
- Integrate with Jaeger, Zipkin, or similar
- Monitor API response times and vector search performance

## License

Apache 2.0 - See LICENSE files for details.
