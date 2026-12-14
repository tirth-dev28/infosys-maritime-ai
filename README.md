<div align="center">

# FreightQuote AI

### Intelligent Freight Quotation & Logistics Operations Platform

**A unified freight-workflow application with AI agents and an AI Copilot powered by SQL, RAG, and taught knowledge.**


![Status](https://img.shields.io/badge/Project-Under%20Development-blue)
![Documentation](https://img.shields.io/badge/Docs-README-brightgreen)
![Deployment](https://img.shields.io/badge/Deployment-Colab%20%7C%20Docker-informational)

</div>

---

## 📌 Project Overview

FreightQuote AI is a freight and logistics management application that brings supported freight workflows into one interface. It combines operational modules with AI agents and an AI Copilot to help users work with freight information and retrieve answers from structured data and a project knowledge base.

The Copilot is designed around three answer approaches:

- **SQL** – answers based on structured application data.
- **RAG (Retrieval-Augmented Generation)** – answers grounded in relevant knowledge-base content, with sources where available.
- **Taught answers** – answers drawn from a curated question-and-answer dataset.

## 🎯 Problem and Solution

### Problem

Freight-related work can involve multiple activities—quotations, routes, pricing, weather, customs, carrier information, and shipment tracking. When information and workflows are separated, users may need to move between different tools and manually locate relevant information.

### Solution

FreightQuote AI brings the freight modules implemented in this project into one application. Role-based access separates user capabilities, while AI agents and the Copilot provide additional automation and question-answering capabilities.

### Project objectives

1. Provide a central interface for the freight workflows implemented in the application.
2. Apply role-based access to supported pages and actions.
3. Provide AI agents with simulator views for testing.
4. Answer questions using the implemented SQL, RAG, and taught-answer methods.
5. Document deployment, testing, performance, and known limitations clearly.

---

## ✨ Key Features

The application includes these modules.

| Module | Purpose |
|---|---|
| Authentication | Login and registration |
| Profile | User profile view and supported profile actions |
| Home dashboard | Main application overview |
| Quote Desk | Freight quotation workflow |
| Route | Route-related information and operations |
| Pricing | Freight pricing information or calculations |
| Weather | Weather information for supported workflows |
| Customs | Customs-related information or operations |
| Carriers | Carrier-related information |
| Live Track | Shipment or freight tracking view |
| Data Feeder | Data input or ingestion workflow |
| AI Agents | Automated tasks supported by the implemented agents |
| Agent Simulators | Run and inspect agent test scenarios |
| Actions & Approvals | Review and approval of supported actions |
| Audit Log | Review recorded application actions |
| Admin Dashboard | Administrative overview and controls |
| System Check | Check the health of supported services |
| Roles & Access | Role-based permissions |
| Copilot Insights | Insights exposed by the Copilot interface |

## 🤖 AI Agents and AI Copilot

### AI Agents

AI agents automate supported tasks in the freight workflow. Each agent has a Simulator tab where you can give it a test input, run it and inspect the result before relying on it.

### AI Copilot

The Copilot supports the following answer types.

| Answer type | How it should work | Evidence to include |
|---|---|---|
| SQL answer | Uses structured application data to answer a question | Answer and chart screenshot |
| RAG answer | Retrieves relevant knowledge-base content | Answer with source references |
| Taught answer | Uses a matching entry from the taught-question dataset | Example taught question and answer |
| Unknown answer | Indicates when it cannot provide a reliable answer | “I do not know” example |
| Translated question | Handles a question in a supported language | Original question and translated response |

When the Copilot cannot find a reliable answer, it says that it does not know.

---

## 🏗️ System Architecture

The diagram shows how the main parts of the application connect.

```mermaid
flowchart TD
    USER[User] --> APP[FreightQuote AI Application]
    APP --> AUTH[Authentication and Role Access]
    APP --> MODULES[Freight Workflow Modules]
    APP --> AGENTS[AI Agents and Simulators]
    APP --> COPILOT[AI Copilot]

    AUTH --> DATA[(Application Data)]
    MODULES --> DATA

    COPILOT --> SQL[SQL Answering]
    COPILOT --> RAG[RAG Retrieval]
    COPILOT --> TA[Taught Questions]

    RAG --> KB[(Knowledge Base)]
    TA --> CSV[(Taught Questions Dataset)]
    SQL --> DATA
```

### Technology stack

| Layer | Technology | Role in this project |
|---|---|---|
| Backend | FastAPI | Application logic and APIs |
| Language | Python | Main implementation |
| Database | SQLite | Persistent application data |
| Security | JWT and role-based access control | Login sessions and permissions |
| Deployment | Google Colab / Docker | Running the application |

### Repository structure

```text
FreightQuoteAI/
├── README.md
├── requirements.txt
├── application source files
├── configuration files
├── notebooks
├── screenshots/
└── Milestone4/
    ├── Dockerfile
    ├── docker-compose.yml
    ├── docker-compose.gpu.yml
    ├── entrypoint.sh
    ├── .env.example
    ├── requirements.txt
    ├── README.md
    ├── taught_questions.csv
    ├── presentation.pptx
    ├── presentation.pdf
    └── screenshots/
```

---

## 🚀 Getting Started

### Prerequisites

Install the tools needed for the way you want to run the project.

- Python 3.
- Git.
- Docker Desktop with Docker Compose, for Docker deployment.
- Google account and Google Colab access, for Colab execution.

### 1. Clone the repository

```bash
git clone <YOUR_GITHUB_REPOSITORY_URL>
cd <YOUR_REPOSITORY_FOLDER>
```

### 2. Create a virtual environment (optional)

**Windows PowerShell**

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
```

**macOS / Linux**

```bash
python3 -m venv .venv
source .venv/bin/activate
```

### 3. Install dependencies

```bash
python -m pip install --upgrade pip
pip install -r requirements.txt
```

### 4. Configure environment variables

1. Copy `.env.example` to `.env`.
2. Add the required values on your own machine.
3. Keep `.env` out of Git.
4. Use safe placeholder values only in `.env.example`.

### 5. Start the application

Start the application through the project notebook in Google Colab, or with Docker as described below.

Then open the local or hosted URL printed by the application.

---

## ☁️ Running in Google Colab

The project notebook runs the application in a Colab runtime.

1. Open the notebook in Google Colab.
2. Connect to a runtime.
3. Run the setup and dependency-installation cells.
4. Configure required secrets using Colab Secrets or the project's documented secure method.
5. Run the notebook cells in the required order.
6. Open the application URL generated by the notebook.
7. Test login, role permissions, main modules, agents, and Copilot.

> Do not paste API keys or tokens into notebook cells that will be shared publicly. Clear sensitive notebook outputs before submission.

---

## 🐳 Running with Docker

The application can run in **FULL**, **LITE** and **OFF** modes.

### Build the image

```bash
docker compose build
```

### Start services

```bash
docker compose up -d
```

### Execution modes

| Mode | Meaning |
|---|---|
| `FULL` | Full configured application stack |
| `LITE` | Lightweight configured stack |
| `OFF` | Docker-managed services disabled or bypassed |

Set the mode using the settings in `Milestone4/.env.example`, then build and start the services with the commands above.

### Docker verification

```bash
docker compose ps
docker images
docker stats
```

For each mode, record:
- Whether the expected services started.
- System Check result.
- Model load time, if applicable.
- Memory usage.
- Any warnings or unavailable features.

GPU deployment uses `docker-compose.gpu.yml`:

```bash
docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d
```

---

## 👥 User Roles and Access

| Role | Access |
|---|---|
| Admin | User management, system settings, roles, permissions, and permitted admin pages |
| Freight Broker | Freight quotation and broker workflows permitted by the application |
| Customer | Customer-facing pages and actions permitted by the application |
| Auditor | Audit and review pages permitted by the application |

### Demo accounts

Demo accounts are used for evaluation. Passwords are shared privately.

A user who tries an action that their role does not allow gets **403 Forbidden**.

---

## 📚 Knowledge Base and Taught Questions

The knowledge base supports the Copilot in two ways: documents for RAG answers and a taught-question file (`taught_questions.csv`) for prepared answers.

1. Documents are added to the knowledge base.
2. Each document is split into smaller chunks.
3. The chunks are indexed so they can be searched.
4. For a question, the Copilot retrieves the relevant chunks and shows sources where available.

---

## 📊 Evaluation and Performance

Performance is checked by asking the same set of test questions before and after each change, then comparing the results.

| Metric | What it shows | How to measure it |
|---|---|---|
| Answer rate | How many questions get a correct answer | Correct answers divided by total questions |
| Model load time | How long the model takes to become ready | Time from start-up to ready |
| Memory usage | How much memory the application needs | `docker stats` while it is running |
| Seconds per answer | How fast the Copilot replies | Average time across the test questions |

### What can be tuned

- Prompt and answer format.
- Knowledge-base content and chunk size.
- Retrieval settings.
- SQL queries and question routing.
- Caching and model loading.

### Known limitations

- The Copilot can only answer from the application data, knowledge base and taught questions.
- Questions outside these sources may get an "I do not know" reply.
- Some services may not be available in every deployment mode.


### 3. Agents, actions, and administration

Screenshots:
- Each implemented agent: one representative run and its Simulator tab.
- Actions and approvals.
- Audit log.
- Admin dashboard.
- System Check.
- Roles and access.

### 4. Copilot and knowledge base

Screenshots:
- Teach Copilot showing the verified taught-question total.
- Copilot insights.
- SQL answer with a chart.
- RAG answer with sources.
- Taught answer.
- “I do not know” response.
- Translated question.
- Knowledge-base documents and chunks.

### 5. Docker and final submission

Screenshots:
- `docker compose ps`.
- `docker images`.
- System Check in FULL, LITE, and OFF modes.
- `docker stats`.
- GitHub repository.
- Final presentation slides.

---

## 📦 Requirements

Install dependencies with:

```bash
pip install -r requirements.txt
```

Main packages are listed below.

| Package | Purpose in this project |
|---|---|
| FastAPI | Application logic and APIs |

The complete list with versions is in `requirements.txt`.

---

## ✅ What Was Built

- [ ] Freight workflow pages.
- [ ] Login, registration, and profile.
- [ ] Role-based access for the supported roles.
- [ ] AI agents and agent simulators.
- [ ] AI Copilot SQL responses.
- [ ] AI Copilot RAG responses with sources.
- [ ] Taught-question dataset and answer flow.
- [ ] Actions, approvals, and audit log.
- [ ] Knowledge-base document and chunk workflow.
- [ ] Docker deployment modes.
- [ ] System checks and performance evaluation.
- [ ] Final presentation and project documentation.



## 🛠️ Problems Faced and Fixes

These problems came up during development and were worked on.

| Problem | What was needed |
|---|---|
| Login and Create Account fields were not read unless Enter was pressed | Read the typed values when the button is clicked |
| New password page did not appear after a correct OTP | Move the user to the password step after verification |
| Dashboard did not open after a correct login | Open the dashboard after successful login |
| Refreshing the page logged the user out | Keep the session and current page after refresh |

---

## 🔮 Future Enhancements

Planned improvements:
- Expand test coverage for agents and Copilot.
- Improve answer quality and knowledge-base coverage.
- Improve monitoring, error handling, and performance.
- Add further freight-service integrations.
- Improve automated deployment and regression testing.

## 🔐 Security and Data Handling

- Never commit `.env` files containing secrets.
- Never publish API keys, access tokens, private credentials, or real user passwords.
- Use demo accounts for demonstrations.
- Do not commit `.db` files if prohibited by the project submission instructions.
- Review notebook outputs and screenshots for sensitive information before pushing.
- Keep `.env.example` limited to variable names and safe placeholder values.



<div align="center">

**FreightQuote AI — Project Documentation**

*Keep this README aligned with the exact code and evidence submitted for evaluation.*

</div>
