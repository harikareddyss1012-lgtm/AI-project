# Customer Support RAG API

A retrieval-augmented Q&A, triage, and reply-drafting API over a support ticket archive.
Retrieval runs locally with ChromaDB; generation runs on **Ollama**, a **built-in zero-cost local extractor**, or **Anthropic Claude**.

This is a **backend-only API service**. You do not need any frontend or external paid API keys to run and test it.

---

## 📁 Project Structure

```
customer-support-rag/
├── app/               # FastAPI backend application (routes, RAG engine, models)
├── documents/         # Ticket datasets for vector indexing
├── chroma_db/         # Local ChromaDB vector database
├── .venv/             # Python virtual environment
├── .env.example       # Environment template
├── requirements.txt   # Dependencies
├── run.py             # Server launcher script
└── README.md          # Project guide
```

---

## 🚀 Quick Start (Run the API)

### 1. Setup Virtual Environment (First time only)
```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
```

### 2. Start the API Server
```bash
./.venv/bin/python run.py
```
*The server will start on `http://127.0.0.1:8000`.*

---

## 🧪 How to Test the API

### Method 1: Interactive Swagger UI (Recommended — No Code Needed)

Open **[http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)** in any web browser.

1. Click on any endpoint (e.g. `POST /api/chat` or `POST /api/triage`).
2. Click **Try it out**.
3. Edit the pre-filled request body and click **Execute**.
4. View real-time JSON responses and citations directly in your browser.

> Alternative reference view: **[http://127.0.0.1:8000/redoc](http://127.0.0.1:8000/redoc)**

---

### Method 2: Test via Simple Terminal Commands (`curl`)

Open a new terminal window and run these simple commands:

#### 1. Check API Health & Status
```bash
curl -s http://127.0.0.1:8000/api/health
```

#### 2. Ask a Question (RAG Chat)
```bash
curl -s -X POST http://127.0.0.1:8000/api/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "How do I get a refund for a duplicate charge?"}'
```

#### 3. Triage an Incoming Ticket (Classification)
```bash
curl -s -X POST http://127.0.0.1:8000/api/triage \
  -H "Content-Type: application/json" \
  -d '{"subject": "Cannot log in", "body": "My password reset link expires immediately."}'
```

#### 4. Draft a Support Reply
```bash
curl -s -X POST http://127.0.0.1:8000/api/draft-reply \
  -H "Content-Type: application/json" \
  -d '{"subject": "Cannot log in", "body": "My password reset link expires immediately.", "tone": "friendly"}'
```

#### 5. List All Indexed Tickets
```bash
curl -s http://127.0.0.1:8000/api/tickets
```

---

## 🌐 Share API for Others to Test

To let team members on the same network test your API:

1. Find your local Mac IP address:
   ```bash
   ipconfig getifaddr en0
   ```
2. Share the Swagger link with them:
   `http://<YOUR-IP>:8000/docs`

They can open that link in their browser and test all endpoints interactively without installing anything!

---

## 💡 AI Generation Modes (100% Free or Cloud)

No paid API key is required. Out-of-the-box, the server runs in **Zero-Cost Free Mode**:

- **Local Extractor (Default — $0 Cost)**: Grounded answers and citations are compiled directly from vector search without calling external LLM APIs.
- **Ollama (100% Free Local Conversational AI)**: Install Ollama on your Mac (`brew install ollama`) and run `ollama run llama3.2`. The API auto-detects it!
- **Anthropic Claude (Optional Cloud AI)**: Copy `.env.example` to `.env`, set `LLM_PROVIDER=anthropic`, and set `ANTHROPIC_API_KEY=sk-ant-...`.

---

## 📋 API Endpoints Reference

| Method | Path | Purpose |
| :--- | :--- | :--- |
| `GET` | `/api/health` | Check backend status and index chunk count |
| `GET` | `/api/stats` | Collection statistics by category/priority/status |
| `GET` | `/api/tickets` | List and search support tickets |
| `GET` | `/api/tickets/{id}` | Retrieve a specific ticket by ID |
| `DELETE` | `/api/tickets/{id}` | Delete a ticket from the vector index |
| `POST` | `/api/search` | Perform raw vector similarity search |
| `POST` | `/api/triage` | Classify incoming ticket (category, priority, sentiment) |
| `POST` | `/api/draft-reply` | Generate support reply grounded in past resolutions |
| `POST` | `/api/ingest` | Re-index files in `documents/` |
| `POST` | `/api/ingest/upload` | Upload `.json`/`.csv`/`.md` ticket datasets |
