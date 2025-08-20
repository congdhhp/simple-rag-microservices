# Chain Server Service

The Chain Server is the core service that handles RAG (Retrieval-Augmented Generation) logic, document ingestion, and response generation.

## Overview

This service implements:
- **Document Ingestion**: Processing and vectorizing uploaded documents
- **RAG Chain**: Retrieval-augmented response generation 
- **LLM Chain**: Direct LLM responses without retrieval
- **Document Search**: Similarity search in the knowledge base
- **Document Management**: CRUD operations for ingested documents

## Architecture

```
chain-server/
├── Dockerfile              # Container definition
├── server.py               # FastAPI application
├── chains.py               # RAG implementation (NvidiaAPICatalog class)
├── base.py                 # BaseExample interface
├── utils.py                # Utility functions
├── configuration.py        # Configuration management
├── tracing.py             # OpenTelemetry instrumentation
├── requirements.txt       # Python dependencies
└── __init__.py
```

## API Endpoints

### Document Management

#### Upload Document
```http
POST /documents
Content-Type: multipart/form-data

file: document.pdf
```

#### List Documents
```http
GET /documents
```

#### Delete Documents
```http
DELETE /documents
Content-Type: application/json

{
  "filenames": ["document1.pdf", "document2.txt"]
}
```

### Text Generation

#### Generate Response
```http
POST /generate
Content-Type: application/json

{
  "messages": [
    {"role": "user", "content": "What is machine learning?"}
  ],
  "use_knowledge_base": true,
  "max_tokens": 1024,
  "temperature": 0.7
}
```

#### Search Documents
```http
POST /search
Content-Type: application/json

{
  "content": "machine learning concepts",
  "num_docs": 5
}
```

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `EXAMPLE_PATH` | basic_rag/langchain | Example configuration path |
| `APP_VECTORSTORE_URL` | http://milvus:19530 | Vector database URL |
| `APP_VECTORSTORE_NAME` | milvus | Vector database type |
| `APP_LLM_MODELNAME` | meta/llama3-70b-instruct | LLM model |
| `APP_LLM_MODELENGINE` | nvidia-ai-endpoints | LLM engine type |
| `APP_LLM_SERVERURL` | "" | Custom LLM server URL |
| `APP_EMBEDDINGS_MODELNAME` | nvidia/nv-embedqa-e5-v5 | Embedding model |
| `APP_EMBEDDINGS_MODELENGINE` | nvidia-ai-endpoints | Embedding engine |
| `APP_EMBEDDINGS_SERVERURL` | "" | Custom embedding server URL |
| `APP_TEXTSPLITTER_MODELNAME` | Snowflake/snowflake-arctic-embed-l | Text splitter model |
| `APP_TEXTSPLITTER_CHUNKSIZE` | 506 | Text chunk size |
| `APP_TEXTSPLITTER_CHUNKOVERLAP` | 200 | Text chunk overlap |
| `NVIDIA_API_KEY` | - | NVIDIA API key |
| `COLLECTION_NAME` | nvidia_api_catalog | Vector collection name |
| `APP_RETRIEVER_TOPK` | 4 | Number of retrieved docs |
| `APP_RETRIEVER_SCORETHRESHOLD` | 0.25 | Similarity threshold |
| `ENABLE_TRACING` | false | Enable OpenTelemetry tracing |
| `LOGLEVEL` | INFO | Logging level |

## RAG Implementation

The `NvidiaAPICatalog` class in `chains.py` implements the core RAG functionality:

### Document Ingestion
1. Load document using `UnstructuredFileLoader`
2. Split into chunks using sentence transformers
3. Generate embeddings using NVIDIA embedding model
4. Store vectors in Milvus

### RAG Chain Process
1. **Query Processing**: Receive user query
2. **Retrieval**: Search vector store for similar documents
3. **Context Building**: Concatenate retrieved content
4. **Augmentation**: Combine context with user query
5. **Generation**: LLM generates response using augmented prompt

### LLM Chain Process
1. **Direct Processing**: Bypass retrieval step
2. **Generation**: LLM generates response from query only

## Supported File Types

- **Text**: .txt
- **PDF**: .pdf  
- **Markdown**: .md

## Dependencies

Key Python packages:
- `fastapi`: Web framework
- `langchain`: RAG framework
- `langchain-community`: Document loaders
- `langchain-nvidia-ai-endpoints`: NVIDIA API integration
- `pymilvus`: Vector database client
- `sentence-transformers`: Text processing
- `pydantic`: Data validation
- `uvicorn`: ASGI server

## Development

### Running Locally

```bash
# Install dependencies
pip install -r requirements.txt

# Set environment variables
export NVIDIA_API_KEY="your-api-key"
export APP_VECTORSTORE_URL="http://localhost:19530"

# Start server
uvicorn server:app --host 0.0.0.0 --port 8081 --reload
```

### Adding Custom Chains

1. Create a new class inheriting from `BaseExample`
2. Implement required methods:
   - `llm_chain()`
   - `rag_chain()`
   - `ingest_docs()`
3. Update imports in `server.py`

### Testing

```bash
# Test document upload
curl -X POST "http://localhost:8081/documents" \
  -H "accept: application/json" \
  -H "Content-Type: multipart/form-data" \
  -F "file=@test_document.pdf"

# Test generation
curl -X POST "http://localhost:8081/generate" \
  -H "Content-Type: application/json" \
  -d '{
    "messages": [{"role": "user", "content": "Explain the document"}],
    "use_knowledge_base": true
  }'
```

## Monitoring

### Health Checks
- **Endpoint**: `GET /health`
- **Vector Store**: Connection status monitored
- **Models**: Model availability checked

### Logging
- Structured logging with configurable levels
- Request/response tracking
- Performance metrics

### Tracing
- OpenTelemetry integration
- Distributed tracing support
- Custom span creation for RAG operations

## Troubleshooting

### Common Issues

1. **Vector Store Connection**
   - Check Milvus container health
   - Verify network connectivity
   - Review connection parameters

2. **Model Loading**
   - Validate API keys
   - Check model names
   - Monitor memory usage

3. **Document Processing**
   - Verify file format support
   - Check file size limits
   - Review text extraction quality

### Performance Optimization

1. **Chunking Strategy**
   - Adjust chunk size for document types
   - Optimize overlap for better context

2. **Retrieval Tuning**
   - Experiment with similarity thresholds
   - Adjust number of retrieved documents

3. **Caching**
   - Implement embedding caching
   - Cache frequently accessed documents
