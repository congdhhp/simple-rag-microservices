# Vector Database Services

This directory contains the configuration for vector database and optional NIM (NVIDIA Inference Microservices) services that support the RAG system.

## Overview

The vector database services provide:
- **Vector Storage**: High-performance similarity search with Milvus
- **Metadata Management**: Document metadata and indexing
- **Scalable Search**: Distributed vector operations
- **Optional Local Models**: Self-hosted LLM and embedding models via NIM

## Services

### Milvus Vector Database

**Ports**: 19530 (gRPC), 9091 (REST)
**Purpose**: Primary vector storage and similarity search

#### Components:
- **Milvus Standalone**: Main vector database service
- **etcd**: Metadata storage and service discovery
- **MinIO**: Object storage for vector data and logs

#### Configuration:
```yaml
milvus:
  image: milvusdb/milvus:v2.4.15-gpu
  environment:
    ETCD_ENDPOINTS: etcd:2379
    MINIO_ADDRESS: minio:9010
    KNOWHERE_GPU_MEM_POOL_SIZE: 2048;4096
  ports:
    - "19530:19530"  # gRPC
    - "9091:9091"    # HTTP
```

### PostgreSQL with pgvector (Alternative)

**Port**: 5432
**Purpose**: Alternative vector database with SQL support

```yaml
pgvector:
  image: pgvector/pgvector:pg16
  environment:
    POSTGRES_PASSWORD: password
    POSTGRES_USER: postgres
    POSTGRES_DB: api
```

### Elasticsearch (Alternative)

**Port**: 9200
**Purpose**: Alternative search backend with vector support

```yaml
elasticsearch:
  image: docker.elastic.co/elasticsearch/elasticsearch:8.12.2
  environment:
    discovery.type: single-node
    xpack.security.enabled: false
```

## NIM Microservices (Optional)

For local model deployment instead of NVIDIA API endpoints.

### LLM Inference Service

**Port**: 8000
**Purpose**: Local LLM model deployment

```yaml
nemollm-inference:
  image: nvcr.io/nim/meta/llama3-8b-instruct:1.0.3
  environment:
    NGC_API_KEY: ${NGC_API_KEY}
  deploy:
    resources:
      reservations:
        devices:
          - driver: nvidia
            capabilities: [gpu]
```

**Models Available**:
- Llama 3 8B/70B Instruct
- Mixtral 8x7B/8x22B
- CodeLlama variants
- Nemotron models

### Embedding Service

**Port**: 9080 (mapped to 8000 internal)
**Purpose**: Local embedding model deployment

```yaml
nemollm-embedding:
  image: nvcr.io/nim/nvidia/nv-embedqa-e5-v5:1.0.1
  environment:
    NGC_API_KEY: ${NGC_API_KEY}
```

**Models Available**:
- NV-EmbedQA-E5-v5
- NV-EmbedQA-Mistral-7B
- E5-large-v2
- BGE variants

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `DOCKER_VOLUME_DIRECTORY` | . | Host directory for data volumes |
| `POSTGRES_PASSWORD` | password | PostgreSQL password |
| `POSTGRES_USER` | postgres | PostgreSQL username |
| `POSTGRES_DB` | api | PostgreSQL database name |
| `VECTORSTORE_GPU_DEVICE_ID` | 0 | GPU device for vector operations |
| `NGC_API_KEY` | - | NVIDIA NGC API key for NIM |
| `MODEL_DIRECTORY` | - | Local model cache directory |
| `USERID` | - | User ID for container permissions |
| `INFERENCE_GPU_COUNT` | all | Number of GPUs for inference |
| `LLM_MS_GPU_ID` | 0 | GPU ID for LLM service |
| `EMBEDDING_MS_GPU_ID` | 0 | GPU ID for embedding service |

### Service Profiles

Use Docker Compose profiles to deploy specific combinations:

```bash
# Milvus only (default)
docker compose --profile "" up -d

# Milvus + local NIMs
docker compose --profile local-nim up -d

# Milvus + Nemo Retriever
docker compose --profile nemo-retriever up -d

# PostgreSQL only
docker compose --profile pgvector up -d
```

## Volume Management

### Data Persistence

```yaml
volumes:
  - ${DOCKER_VOLUME_DIRECTORY:-.}/volumes/milvus:/var/lib/milvus
  - ${DOCKER_VOLUME_DIRECTORY:-.}/volumes/etcd:/etcd
  - ${DOCKER_VOLUME_DIRECTORY:-.}/volumes/minio:/minio_data
  - ${DOCKER_VOLUME_DIRECTORY:-.}/volumes/data:/var/lib/postgresql/data
```

### Model Cache

```yaml
volumes:
  - ${MODEL_DIRECTORY}:/opt/nim/.cache
```

## Performance Tuning

### Milvus Optimization

```yaml
environment:
  # Memory pool for GPU operations
  KNOWHERE_GPU_MEM_POOL_SIZE: 2048;4096
  
  # Index building parameters
  INDEX_BUILDING_NPROBE: 16
  INDEX_BUILDING_NLIST: 16384
```

### Resource Allocation

```yaml
# GPU memory allocation
shm_size: 20gb
deploy:
  resources:
    reservations:
      devices:
        - driver: nvidia
          device_ids: ['0', '1']  # Multi-GPU
          capabilities: [gpu]
```

## Health Checks

### Milvus
```yaml
healthcheck:
  test: ["CMD", "curl", "-f", "http://localhost:9091/healthz"]
  interval: 30s
  timeout: 20s
  retries: 3
```

### NIM Services
```yaml
healthcheck:
  test: ["CMD", "python3", "-c", "import requests; requests.get('http://localhost:8000/v1/health/ready')"]
  interval: 10s
  timeout: 20s
  retries: 100
```

## Development Setup

### Local Development

```bash
# Start only vector database
docker compose -f docker-compose-vectordb.yaml --profile milvus up -d

# Start with local models
export NGC_API_KEY="your-ngc-key"
export MODEL_DIRECTORY="/path/to/models"
docker compose -f docker-compose-nim-ms.yaml --profile local-nim up -d
```

### Database Initialization

```python
# Milvus collection setup
from pymilvus import connections, Collection, CollectionSchema, FieldSchema, DataType

connections.connect("default", host="localhost", port="19530")

# Define schema
fields = [
    FieldSchema(name="id", dtype=DataType.INT64, is_primary=True, auto_id=True),
    FieldSchema(name="embedding", dtype=DataType.FLOAT_VECTOR, dim=768),
    FieldSchema(name="text", dtype=DataType.VARCHAR, max_length=65535),
    FieldSchema(name="metadata", dtype=DataType.VARCHAR, max_length=65535)
]

schema = CollectionSchema(fields=fields, description="RAG documents")
collection = Collection(name="nvidia_api_catalog", schema=schema)
```

## Monitoring

### Metrics Collection

```yaml
# Milvus metrics
ports:
  - "9091:9091"  # Prometheus metrics endpoint

# Custom metrics
environment:
  MILVUS_METRIC_PORT: 9091
```

### Log Management

```bash
# View service logs
docker compose logs -f milvus
docker compose logs -f etcd
docker compose logs -f minio

# Log rotation
environment:
  LOG_LEVEL: INFO
  LOG_FILE_SIZE_MAX: 100MB
```

## Backup & Recovery

### Data Backup

```bash
# Backup Milvus data
docker exec milvus-standalone milvus-backup create \
  --collection-names "nvidia_api_catalog" \
  --backup-name "backup_$(date +%Y%m%d)"

# Backup volumes
tar -czf backup.tar.gz volumes/
```

### Disaster Recovery

```bash
# Restore from backup
docker exec milvus-standalone milvus-backup restore \
  --collection-suffix "_restored" \
  --backup-name "backup_20240820"
```

## Troubleshooting

### Common Issues

1. **Milvus Connection Failures**
   ```bash
   # Check service health
   curl http://localhost:9091/healthz
   
   # Verify etcd connectivity
   docker exec milvus-etcd etcdctl endpoint health
   ```

2. **GPU Memory Issues**
   ```bash
   # Check GPU usage
   nvidia-smi
   
   # Adjust memory pool size
   environment:
     KNOWHERE_GPU_MEM_POOL_SIZE: 1024;2048
   ```

3. **Storage Issues**
   ```bash
   # Check MinIO health
   curl http://localhost:9010/minio/health/live
   
   # Verify storage space
   df -h volumes/
   ```

### Performance Issues

1. **Slow Vector Search**
   - Increase `nprobe` parameter
   - Optimize index type (IVF_FLAT, HNSW)
   - Consider GPU acceleration

2. **High Memory Usage**
   - Adjust chunk sizes
   - Implement collection partitioning
   - Use memory mapping

3. **Network Latency**
   - Co-locate services
   - Use local storage
   - Optimize batch sizes

## Security

### Access Control

```yaml
# Enable authentication
environment:
  MILVUS_AUTH_ENABLED: true
  MILVUS_USER: admin
  MILVUS_PASSWORD: your_secure_password
```

### Network Security

```yaml
# Restrict external access
ports:
  - "127.0.0.1:19530:19530"  # Bind to localhost only

# Use internal networks
networks:
  internal:
    external: false
```

### Data Encryption

```yaml
# TLS configuration
environment:
  MILVUS_TLS_ENABLED: true
  MILVUS_TLS_CERT: /certs/server.crt
  MILVUS_TLS_KEY: /certs/server.key
```
