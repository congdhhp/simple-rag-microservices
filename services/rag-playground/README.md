# RAG Playground Service

The RAG Playground is a web-based user interface that provides an intuitive way to interact with the RAG system, upload documents, and manage the knowledge base.

## Overview

This service provides:
- **Chat Interface**: Interactive conversation with the RAG system
- **Document Upload**: Easy document ingestion through web UI
- **Knowledge Base Management**: View and manage ingested documents
- **Response Modes**: Switch between RAG and direct LLM responses
- **Document Search**: Search through the knowledge base

## Architecture

```
rag-playground/
├── Dockerfile               # Container definition
├── requirements.txt         # Python dependencies
├── default/                 # Default UI mode
│   ├── __main__.py         # Application entry point
│   ├── api.py              # Backend API routes
│   ├── chat_client.py      # Chain server client
│   ├── configuration.py     # Settings management
│   ├── tracing.py          # Observability
│   ├── pages/              # Streamlit pages
│   │   ├── converse.py     # Chat interface
│   │   └── kb.py           # Knowledge base management
│   ├── assets/             # Styling and themes
│   └── static/             # Frontend assets
└── speech/                 # Speech-enabled mode
    ├── __main__.py         # Speech app entry point
    ├── asr_utils.py        # Automatic speech recognition
    ├── tts_utils.py        # Text-to-speech
    └── ... (similar structure)
```

## Features

### Default Mode

#### Chat Interface (`/converse`)
- **Real-time Chat**: Streaming responses from the RAG system
- **Message History**: Persistent conversation history
- **Response Modes**: 
  - Knowledge Base mode (RAG)
  - Direct LLM mode
- **Response Controls**: Temperature, max tokens, top-k settings
- **Copy/Export**: Copy responses or export conversations

#### Knowledge Base Management (`/kb`)
- **Document Upload**: Drag-and-drop or file browser upload
- **Supported Formats**: PDF, TXT, MD files
- **Document List**: View all ingested documents
- **Document Deletion**: Remove documents from knowledge base
- **Upload Progress**: Real-time upload status
- **Search Interface**: Search through document content

### Speech Mode

All default features plus:
- **Voice Input**: Speak queries instead of typing
- **Audio Output**: Text-to-speech for responses
- **Hands-free Operation**: Complete voice-driven interaction
- **RIVA Integration**: NVIDIA RIVA for ASR/TTS

## Configuration

### Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `APP_SERVERURL` | http://chain-server | Chain server URL |
| `APP_SERVERPORT` | 8081 | Chain server port |
| `APP_MODELNAME` | meta/llama3-70b-instruct | Model name for display |
| `ENABLE_TRACING` | false | Enable OpenTelemetry tracing |
| `OTEL_EXPORTER_OTLP_ENDPOINT` | http://otel-collector:4317 | Tracing endpoint |

### Build Arguments

| Argument | Default | Description |
|----------|---------|-------------|
| `PLAYGROUND_MODE` | default | UI mode (default/speech) |

## UI Components

### Chat Interface

```python
# Example chat interaction
{
  "user_message": "What is machine learning?",
  "use_knowledge_base": true,
  "temperature": 0.7,
  "max_tokens": 1024,
  "top_k": 40,
  "top_p": 0.9
}
```

### Document Management

```python
# Upload document
files = {"file": ("document.pdf", file_content, "application/pdf")}
response = requests.post(f"{server_url}/documents", files=files)

# List documents
response = requests.get(f"{server_url}/documents")
documents = response.json()

# Delete documents
payload = {"filenames": ["document1.pdf", "document2.txt"]}
response = requests.delete(f"{server_url}/documents", json=payload)
```

## API Integration

The playground communicates with the chain server through HTTP APIs:

### Chat Client (`chat_client.py`)

```python
class ChatClient:
    def stream_generate(self, messages, use_knowledge_base=True, **kwargs):
        """Stream responses from chain server"""
        
    def upload_documents(self, files):
        """Upload documents to knowledge base"""
        
    def list_documents(self):
        """Get list of ingested documents"""
        
    def delete_documents(self, filenames):
        """Delete documents from knowledge base"""
        
    def search_documents(self, query, num_docs=5):
        """Search through document content"""
```

## Styling & Themes

### Kaizen Theme
- Custom CSS styling in `assets/kaizen-theme.css`
- Dark/light mode support
- Responsive design for mobile/desktop
- NVIDIA branding elements

### Customization
```css
/* Custom theme overrides */
.main-header {
    background: linear-gradient(90deg, #76b900, #00a3e0);
}

.chat-message {
    border-radius: 8px;
    margin: 8px 0;
}
```

## Development

### Running Locally

```bash
# Install dependencies
pip install -r requirements.txt

# Set environment variables
export APP_SERVERURL="http://localhost"
export APP_SERVERPORT="8081"

# Start default mode
python -m default --port 8090

# Start speech mode
python -m speech --port 8090
```

### Adding Custom Pages

1. Create new page in `default/pages/` or `speech/pages/`
2. Implement Streamlit interface
3. Add navigation in main app
4. Update routing if needed

### Customizing UI

```python
# pages/custom_page.py
import streamlit as st
from chat_client import ChatClient

def render_custom_page():
    st.title("Custom RAG Interface")
    
    # Your custom UI components
    user_input = st.text_input("Enter your query:")
    
    if st.button("Generate"):
        client = ChatClient()
        response = client.stream_generate([
            {"role": "user", "content": user_input}
        ])
        st.write(response)
```

## Dependencies

Key Python packages:
- `streamlit`: Web framework for UI
- `requests`: HTTP client for API calls
- `pandas`: Data manipulation
- `plotly`: Interactive visualizations
- `nvidia-riva-client`: Speech services (speech mode)
- `opentelemetry-*`: Observability

## Deployment

### Docker Build

```bash
# Build default mode
docker build --build-arg PLAYGROUND_MODE=default -t rag-playground .

# Build speech mode  
docker build --build-arg PLAYGROUND_MODE=speech -t rag-playground-speech .
```

### Environment Setup

```bash
# Production environment
export APP_SERVERURL="https://api.your-domain.com"
export APP_SERVERPORT="443"
export ENABLE_TRACING="true"
```

## Speech Mode Setup

### RIVA Configuration

```python
# ASR (Automatic Speech Recognition)
ASR_CONFIG = {
    "server": "localhost:50051",
    "language": "en-US",
    "model": "riva_streaming_asr",
    "channels": 1,
    "sample_rate": 16000
}

# TTS (Text-to-Speech)
TTS_CONFIG = {
    "server": "localhost:50051", 
    "voice": "English-US.Female-1",
    "language": "en-US",
    "sample_rate": 22050
}
```

### Audio Setup
- Microphone access required
- Audio codec support
- WebRTC for real-time processing

## Monitoring

### User Analytics
- Page views and user sessions
- Document upload metrics
- Query patterns and response times

### Performance Metrics
- UI responsiveness
- Server communication latency
- Document processing times

### Error Tracking
- Upload failures
- API communication errors
- User session issues

## Troubleshooting

### Common Issues

1. **Chain Server Connection**
   ```bash
   # Check server connectivity
   curl http://chain-server:8081/health
   ```

2. **File Upload Problems**
   - Check file size limits
   - Verify supported formats
   - Review network timeouts

3. **Speech Mode Issues**
   - Verify RIVA server availability
   - Check microphone permissions
   - Review audio codec support

### Performance Optimization

1. **UI Responsiveness**
   - Implement response streaming
   - Add loading indicators
   - Optimize large document handling

2. **Memory Management**
   - Clear conversation history periodically
   - Optimize file upload handling
   - Monitor browser memory usage

3. **Network Optimization**
   - Compress API responses
   - Implement request caching
   - Use connection pooling
