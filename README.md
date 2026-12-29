# 🏥 AI Hospital Resource Allocation System

[![Python](https://img.shields.io/badge/Python-3.11+-3776AB?logo=python&logoColor=white)](https://www.python.org/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![LangGraph](https://img.shields.io/badge/LangGraph-Agentic%20Workflow-1C3C3C)](https://www.langchain.com/langgraph)
[![Streamlit](https://img.shields.io/badge/Streamlit-Frontend-FF4B4B?logo=streamlit&logoColor=white)](https://streamlit.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![CI](https://github.com/nitesh-kumar-pandey/hospital_ai_system/actions/workflows/ci.yml/badge.svg)](https://github.com/nitesh-kumar-pandey/hospital_ai_system/actions/workflows/ci.yml)

A production-ready AI-powered hospital triage and resource management system using **LangGraph**, **FastAPI**, and **Streamlit**.

---

## 📐 Architecture

```mermaid
flowchart TD
    UI["Streamlit Frontend<br/>(Admit Patient | Queue | Dashboard)"] -->|HTTP REST| API["FastAPI Backend<br/>(allocate | patients | discharge | resources | health)"]
    API --> G["LangGraph Workflow"]
    subgraph G [LangGraph Triage Pipeline]
        direction LR
        A[Intake Node] --> B[Priority AI<br/>Claude / Fallback]
        B --> C[Resource Node]
        C --> D[Optimizer Node]
    end
    D --> SVC["Services Layer<br/>(db, smart_doctor, explain, report, email)"]
    SVC --> DB[("SQLite / PostgreSQL<br/>Beds | Doctors | Patients")]
```

---

## 🚀 Quick Start

### 1. Clone & Install

```bash
git clone [https://github.com/nitesh-kumar-pandey/hospital_ai_system.git](https://github.com/nitesh-kumar-pandey/hospital_ai_system.git)
cd hospital_ai_system
pip install -r requirements.txt
```

### 2. Configure Environment

```bash
cp .env.example .env
# Edit .env and add your ANTHROPIC_API_KEY
```

### 3. Run Backend (FastAPI)

```bash
uvicorn app.main:app --reload --port 8000
```

### 4. Run Frontend (Streamlit) — in a new terminal

```bash
streamlit run frontend/streamlit_app.py
```

### 5. Open Browser

- **Streamlit UI:** http://localhost:8501
- **API Docs:** http://localhost:8000/docs
- **Health Check:** http://localhost:8000/health

---

## 🗂️ Project Structure

```text
hospital_ai_system/
├── .github/workflows/
│   └── ci.yml                     # Automated Python syntax check
├── app/
│   ├── main.py                    # FastAPI entrypoint (lifespan + CORS)
│   ├── routes/
│   │   └── patient_routes.py      # REST endpoints
│   ├── graph/
│   │   ├── state.py               # TypedDict for LangGraph state
│   │   ├── workflow.py            # Graph definition + singleton
│   │   └── nodes/
│   │       ├── intake.py          # Input validation & normalization
│   │       ├── priority.py        # Claude AI triage engine
│   │       ├── resource.py        # Resource DB fetch
│   │       └── optimizer.py       # Bed/doctor assignment logic
│   ├── services/
│   │   ├── db_services.py         # SQLite with thread-safe locking
│   │   ├── email_service.py       # Email notifications
│   │   ├── explain_service.py     # Triage decision explanation
│   │   ├── report_service.py      # Report generation
│   │   └── smart_doctor_service.py # Doctor matching & assignment
│   ├── models/
│   │   └── schemas.py             # Pydantic request/response models
│   └── utils/
│       └── __init__.py
├── frontend/
│   └── streamlit_app.py           # Full Streamlit UI
├── .env.example
├── .gitignore
├── CONTRIBUTING.md
├── LICENSE
├── requirements.txt
└── README.md
```

---

## 🧠 How It Works

### LangGraph Pipeline

1. **Intake Node** — Validates and normalizes patient data, assigns UUID, and records timestamps.
2. **Priority Node (Claude AI)** — Evaluates symptoms and vitals with Claude to produce structured JSON (`priority_level`, `priority_score`, `reasoning`). Falls back to rule-based scoring if the LLM fails.
3. **Resource Node** — Fetches live counts of available ICU beds, general beds, and doctors from the database.
4. **Optimizer Node** — Atomically allocates the best available bed and doctor based on priority, placing patients in a waiting queue when resources are full.

### Priority Levels

| Level    | Score  | Action                            |
|----------|--------|-----------------------------------|
| Critical | 85–100 | ICU assignment, immediate         |
| High     | 60–84  | General ward, urgent              |
| Medium   | 35–59  | General ward, semi-urgent         |
| Low      | 1–34   | Outpatient queue                  |

---

## 🌐 API Reference

### `GET /health`
Health check endpoint returning `{ "status": "ok" }`.

### `POST /api/v1/allocate`
Admit and triage a patient.

```json
{
  "patient_name": "John Doe",
  "age": 55,
  "symptoms": "Chest pain, shortness of breath",
  "vitals": {
    "heart_rate": 115,
    "systolic_bp": 170,
    "spo2": 93,
    "temperature": 99.1
  }
}
```

### `GET /api/v1/patients`
List all patients.

### `POST /api/v1/discharge/{patient_id}`
Discharge a patient and free their assigned bed/doctor.

### `GET /api/v1/resources`
Get current resource counts.

---

## 🔒 Production Upgrades

| Component | Dev (current) | Production |
|-----------|--------------|------------|
| Database  | SQLite       | PostgreSQL |
| Caching   | In-memory    | Redis      |
| Queue     | None         | Kafka / RabbitMQ |
| Auth      | None         | JWT / OAuth2 |
| Logging   | stdout       | ELK Stack  |
| Secrets   | .env file    | AWS Secrets Manager / Vault |

---

## 🛡️ Error Handling

- LLM failure → rule-based priority fallback
- Resource conflict → thread lock on allocation
- Missing fields → validation errors returned before the graph runs
- API errors → HTTP 500 with detail message

---

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## 📄 License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.
