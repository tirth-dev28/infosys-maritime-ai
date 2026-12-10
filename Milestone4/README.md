# FreightQuote AI — Milestone 4 Final Submission
## Docker deployment, Mira V4 enhancement, validation and release
**Infosys Springboard · Batch 4 · Team 2**  
**Mentor:** Mohamedsipli M

FreightQuote AI is an agentic maritime freight quotation and fleet-monitoring platform integrating predictive ML, ocean-constrained routing, weather risk, human-supervised decisions, multilingual conversational intelligence and what-if simulation. This submission describes the original integrated Docker application (not the later experimental Enterprise Decision Lab). The mentor provided the foundational platform and reference optimization notebooks; the team integrated deployment, model resource management, Copilot enhancement, simulation and user-interface improvements.

### Architecture and data provenance
- **Frontend/API:** server-driven JavaScript SPA, Leaflet, Apache ECharts, SSE, FastAPI/Uvicorn; JWT, PBKDF2-SHA256 and role-based access control.
- **Operational engine:** LangGraph coordinates Route → Weather → Pricing → Customs → Margin → Documents → Alerts, with conditional route re-planning. Five independent fleet watchers run approximately every 60 seconds. Random Forest regression estimates base freight price; Random Forest classification estimates congestion; Isolation Forest flags unusual quote economics. ReportLab generates PDFs.
- **Data acquisition:** Open-Meteo Forecast (`https://api.open-meteo.com/v1/forecast`) and Marine (`https://marine-api.open-meteo.com/v1/marine`) REST APIs accept latitude/longitude and return JSON. Port observations include wind speed/direction, gusts, temperature, precipitation, weather code, wave height/direction where available. Python processes and caches observations (approximately 15–20 minutes); port observations are stored in `wx_live` and used in `weather_risks`. Route weather samples inform risk scoring and re-planning. Missing external values must not be presented as live observations.
- **Geospatial routing:** Natural Earth coastline mask, navigable sea-lane graph, SciPy Dijkstra and Haversine distances. Geographic data are real but not a certified navigational product.
- **Operational data:** seeded vessels, shipments, freight rates and model training data are synthetic. The Data Feed Center supports CSV, API push, URL feeds and folder inbox, with row validation, idempotency and rejected-record handling; configured real feeds can replace corresponding simulated entities. Live AIS/carrier feeds have not been demonstrated.
- **Governance:** weighted risk = 0.40 weather + 0.30 customs + 0.30 congestion. Missing required customs documents or risk >0.7 causes hold; otherwise price >$50,000 or margin <10% requires review. Approval chains, four-eyes rule and audit logs govern sensitive actions.
- **Digital Twin:** multi-disruption what-if scenarios, Monte Carlo uncertainty estimates, mitigation ranking and optional agent reruns on private data copies. Operational changes require authorized workflows.
- **Mira V4:** reviewed taught answers, authorized read-only SQL, agent evidence, hybrid RAG and contextual LLM generation. Persistent user-scoped conversations, multilingual support and source/route traces distinguish grounded data from general generation. The LLM does not set freight prices.
- **Storage:** SQLite WAL persists operational data, chats, knowledge, preferences and audit records. Docker named volumes retain application data and downloaded models.

## Files and release checklist

Run commands from the extracted `FreightQuote_Integrated_Docker/` directory. The baseline package inspected for this document is `FreightQuote_Integrated_Docker_Password_Fixed.zip`.

| Deliverable | Status / location |
|---|---|
| Dockerfile, `.dockerignore`, `entrypoint.sh`, `.env.example`, `requirements.txt` | Included in integrated source package |
| `docker-compose.yml`, `docker-compose.gpu.yml`, `docker-compose.cpu-lite.yml` | Included; CPU base, NVIDIA override and optional GGUF override |
| Mira V4 source and evaluation tools | Included; `mira_v4.py`, `m4_evaluate.py`, `m4_merge_questions.py`, `validation/` |
| Candidate question bank | `candidate_bank_220.csv`; drafts for review, not a verified deployed export |
| Updated teaching bank | `Mira_V4_Knowledge_668.csv` (separate supplied file); import batches of 500 and 168 rows |
| Actual taught-question export | Export from the active instance via Admin → Teach Copilot; the reconstructed CSV is not an authenticated database export |
| Matched evaluation evidence | `FreightQuote_Before_After_220_Results.csv`, `FreightQuote_Validation_Summary.csv`, `FreightQuote_Validation_Evidence.zip` (separate supplied files) |
| Final presentation | `FreightQuote_AI_Final_Minimal_Revision.pptx` (separately supplied) |
| Screenshots | Retain `Milestone4/Milestone4/screenshots/`, including the customization images below; relative links require the image files in the repository |
| Final PDF and backup video | Attach the matching final versions if available; not independently confirmed here |

The release should exclude private `.env` values, databases, model caches, personal information and tokens. Do not commit seeded demo credentials as production credentials.

## Run commands

### Recommended first run — Docker smoke test (OFF)

Install Docker Desktop / Compose v2, extract the original integrated package, and enter its root. OFF is a diagnostic mode, not the full conversational demonstration.

**macOS/Linux:**
```bash
AI_MODE=OFF docker compose up -d --build
docker compose ps
docker compose logs -f freightquote
```
**Windows PowerShell:**
```powershell
$env:AI_MODE = "OFF"
docker compose up -d --build
docker compose ps
docker compose logs -f freightquote
```
Open http://localhost:8000 and Admin → System Check. OFF retains deterministic SQL, taught answers, app guidance and lexical retrieval; optional LLM and NLLB inference are disabled.

### CPU LITE — observed Mac deployment
```bash
AI_MODE=LITE CPU_BACKEND=torch ENABLE_NLLB=1 ENABLE_EMBED=0 ENABLE_RERANK=0 docker compose up -d --build
```
On an existing compatible image, replace `--build` with `--no-build`. This CPU configuration uses Qwen2.5-0.5B-Instruct FP32 and NLLB-200 distilled 600M FP32; dense embedding and reranking are disabled. Docker on Apple Silicon does not expose NVIDIA CUDA. Expect slow generation and translation. Verify model readiness before demonstration.

### AUTO and optional CPU GGUF
```bash
docker compose up -d --build
AI_MODE=LITE docker compose -f docker-compose.yml -f docker-compose.cpu-lite.yml up -d --build
```
AUTO checks container-visible memory/backend: FULL at >=12 GiB NVIDIA VRAM, LITE at >=4 GiB, or CPU LITE with about 16 GiB available RAM and a configured backend; otherwise OFF. The optional GGUF build targets Qwen2.5-3B-Instruct Q4_K_M and compiles llama.cpp. It is not equivalent to the observed FP32 CPU run; actual GGUF inference needs verification.

### NVIDIA GPU LITE / FULL (Linux or supported Windows WSL2)
```bash
AI_MODE=LITE docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d --build
# Or request FULL on suitable hardware:
AI_MODE=FULL docker compose -f docker-compose.yml -f docker-compose.gpu.yml up -d --build
```
Use one mode at a time. PowerShell users set `$env:AI_MODE` first instead of using a Bash prefix. The NVIDIA override installs CUDA-compatible PyTorch and reserves a GPU. LITE supports NF4; FULL attempts 16-bit loading, with model fallback. The integrated CUDA build is not independently verified. Google Colab/T4 is a separate hosted execution path, subject to runtime availability and quota; it is not the local Docker GPU.

### Diagnostics and shutdown
```bash
docker compose ps
docker compose logs --tail=100 freightquote
docker stats --no-stream
curl -s http://localhost:8000/api/health
docker compose exec freightquote python -m pip check
docker compose exec freightquote python -c "import torch; print(torch.cuda.is_available())"
docker compose down
```
Use the same Compose overrides for diagnostics/shutdown if used at launch. Ctrl+C exits log viewing only. `docker compose down` preserves `app_data` and `hf_cache`; **do not use `down --volumes` unless intentionally deleting stored application data and model cache**. Keep the service private; port 8000 is bound to localhost in the supplied Docker configuration.

## Model architecture and performance measurements

| Model / algorithm | Responsibility |
|---|---|
| Qwen2.5-Instruct (0.5B, 1.5B, 3B, 7B) | Contextual generation; model selection depends on backend and available memory |
| `facebook/nllb-200-distilled-600M` | Translation; 35 application-supported languages, when loaded |
| `sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2` | Optional multilingual dense embeddings |
| `cross-encoder/ms-marco-MiniLM-L-6-v2` | Optional candidate reranking |
| BM25 + optional FAISS/dense retrieval + Reciprocal Rank Fusion | Hybrid RAG; lexical path remains available without dense models |
| Random Forest regressor/classifier; Isolation Forest | Pricing, congestion prediction and anomaly detection respectively |

### Observed integrated Docker CPU run
| Measurement | Observed result | Qualification |
|---|---:|---|
| Mode/backend | LITE / CPU PyTorch FP32 | Mac Apple Silicon; dense/rerank disabled |
| Qwen model | 0.5B Instruct | Loaded on CPU |
| Qwen load | ~168.8 s | Reported model loading time, not container startup |
| NLLB load | ~397 s | Reported model loading time |
| Generation throughput | ~0.2 tokens/s | Single observed generation, not a mean |
| Translation | ~66.8 s | Single observed batch |
| Peak memory / matched 10-question latency | Not measured | Do not invent values |
| FULL CUDA / optional GGUF benchmark | Not verified | Requires actual target hardware |

### Mentor-provided reference optimization notebooks (Gemma 2B)
| Reference comparison | Result |
|---|---:|
| CPU baseline | 22.19 s |
| OpenVINO INT8 | 18.34 s |
| GGUF Q4 | 5.81 s (~3.82× speedup vs baseline) |
| BF16 allocated GPU memory | 4.68 GB |
| INT8 allocated GPU memory | 2.83 GB |
| NF4 allocated GPU memory | 1.93 GB (~58.8% less than BF16) |

These are reference experiments, not integrated Qwen Docker benchmarks. The official assignment requires the same 10 questions in each mode, with load time, memory and per-answer latency. That matched comparison remains undocumented; collect it using System Check, logs, answer traces and `docker stats`.

## Mira V4 teaching and knowledge expansion

The observed Teach Copilot interface displayed **668/200 taught records**, exceeding the numerical teaching goal. The separately reconstructed `Mira_V4_Knowledge_668.csv` has 668 question/answer rows; it is a replacement import bank, not proof of the historical database contents or factual accuracy. Its coverage includes app architecture, maritime routing, pricing, customs, risk, simulation, security, retrieval, multilingual features and deployment.

The original 220-question candidate bank remains the assignment cohort, distributed as follows:

| Topic | Candidates |
|---|---:|
| Incoterms | 25 |
| Customs and HS codes | 25 |
| Shipping documents | 20 |
| Container and cargo types | 20 |
| Freight rates and surcharges | 25 |
| Demurrage and detention | 15 |
| Ports and congestion | 20 |
| Weather and route risk | 20 |
| Marine insurance | 15 |
| Trade finance | 15 |
| App and KPI definitions | 20 |
| **Total** | **220** |

The matched evaluation used a separate neutral 220-question bank (`FreightQuote_Copilot_Matched_Evaluation_220.csv`), not the topic-quota candidate bank above. The enhanced evaluation import accepted 667 of 668 rows; the earlier UI count of 668 is a separate observation.

### Restore / export workflow
1. Export current taught answers first from Admin → Teach Copilot if recovering an existing instance.
2. Review stable Q&A and source provenance. Do not teach current totals, prices or congestion snapshots; use authorized SQL/agent retrieval instead.
3. Import `Mira_V4_Import_Batch_1_500.csv` followed by `Mira_V4_Import_Batch_2_168.csv` (the importer limits each upload to 500 rows; headers `question,answer,keywords,source`, with optional source).
4. Review imported/skipped counts and the UI counter; existing duplicates may affect totals. Export the actual deployed set as `Milestone4/taught_questions.csv`.
5. For formal accuracy evaluation, save baseline responses before teaching, manually assess correctness, retest the same cohort and independently test paraphrases and unknown questions.

Teaching augments stored knowledge and retrieval; it is not fine-tuning Qwen weights. Use `python m4_evaluate.py --help` and `python m4_merge_questions.py --help` for supported CLI operations.

## Evaluation results and answer rate

| Evidence | Result | Interpretation |
|---|---:|---|
| Teach Copilot UI | 668 / 200 | Observed stored taught records; not proof of distinct baseline failures |
| Copilot Insights UI | 7 questions; 86% answered routes | Heuristic response coverage, not manually verified accuracy |
| Exact SQL route | 14% (1 question) | Observed routing statistic |
| Weak/unanswered/error/clarification | 14% (1 question) | Observed dashboard statistic |
| Average exact answer | 4143 ms | Dashboard value for the observed sample |
| Isolated capacity test | 220/220 stored, exported and retrieved exactly | Transport/recall test using candidate answers; not factual accuracy |
| Mira V4 tests | 46/46 | Local functional suite, includes mocks |
| Source regression | 16/16 | Reported local regression suite |
| Tool tests | 12/12 | Local utility suite |
| Latest appearance integration tests | 10/10 | Includes simulator wiring, persistence and appearance |
| **Combined local checks** | **84/84** | Sum of the above four suites, not 84 independent end-to-end GPU trials |

Evidence locations: `validation/mira_v4_tests.txt`, `validation/m4_tool_tests.txt`, `validation/appearance_integration_tests.txt`, `validation/m4_capacity_test.txt`; root README summarizes the source regression suite. Earlier 9-test integration suite overlaps the later 10-test suite and is not counted again.

### Matched before/after evaluation — completed 9 December 2026

**Objective:** compare the original mentor-provided Copilot with the final enhanced Mira V4 application on the same 220-question evaluation bank. This is a whole-application comparison, not an isolated teaching ablation.

**Applications:** `FreightQuote_AI_Final_Code (2).ipynb` (before) and `FreightQuote_AI_T4_Colab_Final_Reviewed (1).ipynb` (after). Both application servers were exercised through their authenticated API, using English, an administrator account and a fresh chat for each question. Both ran locally on CPU without active LLM, embedding or reranking models. The enhanced application accepted 499 + 168 = **667 of 668** teaching records (one rejected). The original application did not receive the enhanced teaching bank.

**Protocol:** 170 exact taught questions, 30 paraphrases and 20 new scenario/holdout candidates; 220 final responses per application (440 total). Seed 42, background worker disabled, domain bootstrap invoked for both. Core ports, shipments, quotes and customs tables matched; vessel counts matched but vessel hashes differed. Distinct test IP headers avoided rate limiting without changing production settings. Scoring used normalized reference-text agreement plus four manually accepted equivalent/core answers (EVAL-114, EVAL-138, EVAL-184 and EVAL-200). Partial or unrelated answers and abstentions did not pass. Reference answers were not independently fact-checked.

| Question group | N | Before passed | After passed | Before agreement | After agreement | Gain (percentage points) |
|---|---:|---:|---:|---:|---:|---:|
| Exact taught question | 170 | 0 | 166 | 0.00% | 97.65% | +97.65 |
| Paraphrase of taught question | 30 | 0 | 2 | 0.00% | 6.67% | +6.67 |
| New scenario / holdout candidate | 20 | 0 | 0 | 0.00% | 0.00% | +0.00 |
| All questions | 220 | 0 | 168 | 0.00% | 76.36% | +76.36 |

| Local API latency (median) | Before | After |
|---|---:|---:|
| All questions | 22.5 ms | 21 ms |
| Exact taught question | 21 ms | 20 ms |
| Paraphrase of taught question | 25 ms | 25.5 ms |
| New scenario / holdout candidate | 56 ms | 25.5 ms |

**Result:** reference-answer agreement improved from 0/220 to 168/220 (76.36%, +76.36 percentage points). Exact taught-question agreement was 166/170 (97.65%). Paraphrase and scenario performance remained limited without the active language and dense-retrieval models. The baseline did return answers, some partially relevant; zero means none passed this particular rubric, not that the application could not answer any question. Local API latency is not GPU generation latency.

**Assignment target:** 90% on 220 questions requires 198 accepted answers. The observed enhanced result is 30 answers below that threshold. The 90% factual accuracy target remains unverified; the current benchmark is reference agreement under non-LLM conditions, not independently adjudicated factual accuracy or a fully independent holdout test. The same ten-question FULL/LITE/OFF model benchmark also remains outstanding.

### Evidence files
- `FreightQuote_Before_After_220_Results.csv`: all questions, reference answers, before/after responses, routes, latency, scores and review notes.
- `FreightQuote_Validation_Summary.csv`: group-level counts, percentages and median latency.
- `FreightQuote_Validation_Evidence.zip`: both raw final SSE response logs, the two CSVs and methodology.

Keep these files with the submission. The following checks are distinct: 668 records observed in the earlier UI; 667 records accepted in this evaluation; 220/220 isolated exact retrieval checks; 84/84 local functional checks; 86% historical routing coverage; and 76.36% matched reference agreement.

## Tuning record — implemented changes and supporting checks

| Issue / question type | Engineering change | Evidence / boundary |
|---|---|---|
| Context-dependent follow-ups | Persistent user/role/chat-scoped memory and prior-answer resolution | Mira tests for route simplification, reopen/restart, role isolation and failed-turn context |
| Live operational figures | Read-only SQL routing and evidence separation from general LLM | Mira tests for live refresh, customer SQL restrictions and general mode grounding |
| Weak or unrelated knowledge matches | Intent handling, taught answers and retrieval relevance checks | Zero-match RAG rejection and paraphrase/contrast tests |
| Unavailable local models | Explicit readiness handling and truthful degraded paths | Model-unavailable test; no claim of equivalent generation in OFF |
| Multilingual and general conversation | NLLB integration, language-aware routing and general assistant paths | Malayalam intent and mocked language/context checks; not a 35-language quality benchmark |
| Unsafe teaching / duplicate transfer | Import validation, review workflow, live-data safeguards and conflict checks | Tool and capacity logs |
| Scenario safety and customization | Private-copy simulator wiring, account-scoped appearance and image validation | Latest appearance integration tests |

This is a source/test-supported engineering tuning record, not a reconstructed list of historical failed live questions. The following question-level examples are from the completed matched run. The engineering changes are application-level changes; the benchmark does not isolate the causal contribution of each change.

| Question (ID) | Before: observed issue | Implemented change | After: observed result |
|---|---|---|---|
| EVAL-001 — What is FreightQuote AI? | Returned a quote table instead of an application description | Taught application knowledge and routing | Correct application description with taught source; pass |
| EVAL-114 — Does the AI Copilot browse the internet? | Returned unrelated fleet watcher findings | Application knowledge grounding | Explained no unrestricted browsing; pass |
| EVAL-138 — What is Reciprocal Rank Fusion in the AI Copilot? | Reported no relevant document | Taught knowledge and lexical retrieval | Explained fusion of lexical and dense rankings with sources; pass |
| EVAL-184 — Which component examines required customs paperwork? | Returned a customs rules table | Application knowledge and intent handling | Identified customs agent and document checks; pass |
| EVAL-200 — Why does the database use a write-ahead log? | Returned unrelated fleet watcher findings | Taught technical knowledge | Explained WAL and reader-writer concurrency; pass |
| EVAL-139 — Which embedding model does the AI Copilot support? | Did not pass reference rubric | Knowledge expansion and relevance checks | Abstained due to insufficient relevant evidence; fail |
| EVAL-219 — Quote with risk 0.75, all documents present, price $20,000 and margin 20% | Did not pass reference rubric | Governance rules and evidence routing | Abstained instead of identifying hold status; fail |

The remaining 52 failures indicate a need for improved paraphrase retrieval, intent routing and scenario reasoning, followed by an independent GPU-enabled evaluation.

## Engineering challenges, fixes and future scope

- **Cross-platform deployment:** container-visible GPU/RAM checks and CPU FP32 fallback address Apple Silicon/CUDA incompatibility; separate NVIDIA and optional GGUF build paths remain subject to hardware verification.
- **Resource-constrained inference:** hardware-aware Qwen model selection, optional NLLB/embedding/reranking, named model-cache volume and explicit readiness diagnostics reduce repeated downloads and resource contention.
- **Grounding and context:** authorized SQL, specialist evidence, reviewed knowledge, retrieval relevance checks and persistent memory mitigate unsupported answers. Unknown requests should be acknowledged rather than fabricated.
- **External data reliability:** REST JSON parsing, weather caching, validation, feed idempotency and rejected-record handling separate real input from synthetic operational records.
- **Operational governance:** risk gates, approval chains, audit logging and private-copy scenarios separate simulation from authorized changes.
- **Persistence and usability:** SQLite WAL, named volumes, login/role controls and user-specific crop-based appearance settings support repeatable demonstrations.

### Future scope (not implemented as production capabilities)
Live AIS, port/carrier and ERP/TMS feeds; validated real freight-rate training data; paired factual and multilingual evaluation; carbon-aware multi-objective routing; mobile operational alerts; scalable cloud/Kubernetes deployment; task-specific larger-model inference where justified by cost and latency; field validation and production security review.

## Team members and Milestone 4 task distribution

The following member-to-role mapping follows the order confirmed by the team:

| Member | Assigned responsibility | Milestone 4 contribution |
|---|---|---|
| **Gudavalli Baby Sadguru Bhavana** | **Member 1 — Docker & Application Deployment** | Convert the final application into a Docker-compatible project; create the Dockerfile, Docker Compose files and `.dockerignore`; prepare `requirements.txt` and `.env.example`; configure database persistence, volumes, ports and health checks; resolve dependency and deployment errors; test the application in Docker; and collect deployment screenshots. |
| **Tirth Tusharkumar Thakkar** | **Member 2 — CPU/GPU Optimization & AI Modes** | Implement hardware detection and FULL, LITE and OFF modes; configure CPU/GPU quantization; optimize Qwen and NLLB model loading; implement mode fallback; resolve memory/model compatibility issues; benchmark load time, memory and response speed; and collect performance evidence. |
| **Aparna Pulimoottil Jaykumar** | **Member 3 — AI Copilot Tuning & Knowledge Base** | Consolidate member question contributions; measure baseline answer rate and identify weak responses; import questions and expand the knowledge base; improve intents, synonyms and answer accuracy; ground live-data answers in the database; improve citations and response formatting; retest the question set; implement evaluation tooling and knowledge export; target at least 90% answer accuracy (completed matched non-LLM reference agreement: 76.36%; factual accuracy target not established). Additionally, developed profile photo, profile cover and workspace background customisation with image cropping options for all three features. |
| **Venu Kumar P J** | **Member 4 — Presentation, README & Submission** | Create the 8-slide PowerPoint and PDF; prepare this Milestone 4 README and update the Overall README; collect and organize screenshots; document team contributions and technical details; coordinate the backup demo video; and verify the GitHub folder structure and final submission. |

### Shared responsibilities of all four members

- Assignment target: each member contributes **55 unique unanswered questions**, with suitable answers and keywords, for a team target of **220 questions**. Rephrased duplicates should not be counted as unique questions.
- Participate in Docker setup, deployment and testing.
- Test the application and AI Copilot functionality.
- Provide screenshots and technical details of individual contributions.
- Participate in final integration, debugging and the demonstration.
- Understand the complete project and be prepared to explain it during evaluation.

The role allocation records responsibility, not proof that a task has passed testing. Actual completion, benchmark values, question-import counts and answer-rate results must be supported by the corresponding project evidence and evaluation outputs.

## Final Milestone 4 outcome

The integrated application combines Docker deployment, hardware-aware AI modes, maritime quotation and monitoring agents, Digital Twin simulation, multilingual Copilot knowledge retrieval and personalized user interfaces. The completed local matched evaluation demonstrates improved reference agreement, especially for taught questions, while identifying remaining limitations on paraphrased and unseen questions. The application is a prototype with synthetic operational records and real weather/geographical inputs, not a production-validated freight decision system.

**Outstanding verification:** independent factual review, active-model FULL/LITE/OFF ten-question benchmark (including memory and load times), GPU-enabled paraphrase/scenario evaluation, and confirmation of final release assets. These are not represented as completed tests.

## Screenshots and captions

The following original screenshot references and customization images are retained. Relative screenshot paths resolve when the corresponding files are placed under `Milestone4/Milestone4/screenshots/`. Captions describe the interfaces, not an independent test of every feature.

### 01 – Login

![Login](/Milestone4/Milestone4/screenshots/01-login.png)

*Login page.*

This screen demonstrates the authentication entry point. A registered user enters credentials and is granted access after they are validated.

---

### 02 – Register

![Register](/Milestone4/Milestone4/screenshots/02-register.png)

*Registration page.*

This screen demonstrates how a new user account is created and entered into the application.

---

### 03 – Profile

![Profile](/Milestone4/Milestone4/screenshots/03-profile.png)

*User profile page.*

This screen confirms that the application provides a profile view for the currently authenticated user.

---

### 04 – Quote desk

![Quote desk](/Milestone4/Milestone4/screenshots/04-quote-desk.png)

*Quote desk page.*

The Quote Desk is the workspace for entering or reviewing freight quotation information and related shipment details.

---

### 05 – Route

![Route](/Milestone4/Milestone4/screenshots/05-route.png)

*Route page.*

The Route module presents route-related information that can support shipment planning and comparison.

---

### 06 – Weather

![Weather](/Milestone4/Milestone4/screenshots/06-weather.png)

*Weather page.*

The Weather module surfaces weather conditions that may need to be considered when reviewing shipping routes and schedules.

---

### 07 – Customs

![Customs](/Milestone4/Milestone4/screenshots/07-customs.png)

*Customs page.*

The Customs module provides access to customs-related information used during freight and international trade workflows.

---

### 08 – Carriers

![Carriers](/Milestone4/Milestone4/screenshots/08-carriers.png)

*Carriers page.*

The Carriers module lets users view carrier-related information relevant to arranging freight movement.

---

### 09 – Data Feeder

![Data Feeder](/Milestone4/Milestone4/screenshots/09-data-feeder.png)

*Data Feeder page.*

The Data Feed Center handles CSV uploads, API push, URL feeds, folder inbox and quality/rejects; Open-Meteo weather ingestion is a separate automatic integration.

---

### 10 – Route simulator

![Route simulator](/Milestone4/Milestone4/screenshots/10-route-simulator.png)

*Route agent Simulator tab.*

The Simulator tab allows a user to test a route scenario and inspect the resulting simulation.

---

### 11 – Weather simulator

![Weather simulator](/Milestone4/Milestone4/screenshots/11-weather-simulator.png)

*Weather agent Simulator tab.*

This demonstrates how a weather scenario can be tested in the simulator and how its displayed result can be reviewed.

---

### 12 – Customs simulator

![Customs simulator](/Milestone4/Milestone4/screenshots/12-customs-simulator.png)

*Customs agent Simulator tab.*

This shows how a customs-related scenario can be entered and tested through the simulator.

---

### 13 – Margin simulator

![Margin simulator](/Milestone4/Milestone4/screenshots/13-margin-simulator.png)

*Margin agent Simulator tab.*

This demonstrates scenario testing for margin-related values.

---

### 14 – Approvals

![Approvals](/Milestone4/Milestone4/screenshots/14-approvals.png)

*Approval queue and decision workflow.*

This demonstrates the approval workflow for operations that require review or authorization before completion.

---

### 15 – Audit log

![Audit log](/Milestone4/Milestone4/screenshots/15-audit-log.png)

*Audit log.*

The audit log provides traceability by recording application activities so that users can review what happened and its recorded status.

---

### 16 – Admin dashboard

![Admin dashboard](/Milestone4/Milestone4/screenshots/16-admin-dashboard.png)

*Admin dashboard.*

This is the administrative workspace for monitoring and managing the application features available to an administrator.

---

### 17 – System Check

![System Check](/Milestone4/Milestone4/screenshots/17-system-check.png)

*System Check showing selected mode, device and model status.*

System Check helps verify the runtime configuration and whether the expected services, hardware and model components are available.

---

### 18 – Roles and access

![Roles and access](/Milestone4/Milestone4/screenshots/18-roles-access.png)

*Roles, permissions and access controls.*

This demonstrates role-based access management and how permissions determine which application operations users can access.

---

### 19 – Teach Copilot

![Teach Copilot](/Milestone4/Milestone4/screenshots/19-teach-copilot-200.png)

*Teach Copilot question management interface.*

This demonstrates the teaching interface; the later observed dashboard showed 668/200 taught records. The filename reflects the original screenshot naming convention.

---

### 20 – Copilot insights

![Copilot insights](/Milestone4/Milestone4/screenshots/20-copilot-insights.png)

*Copilot Insights evaluation interface.*

Copilot Insights reports routing and timing statistics; it does not independently establish factual accuracy.

---

### 21 – LITE mode System Check

![LITE mode System Check](/Milestone4/Milestone4/screenshots/21-docker-lite.png)

*LITE mode System Check and active model/device.*

This documents the CPU LITE configuration. Interpret the model/device and performance values using the observed-run table above.

---

### 22 – Profile photo customisation

![Profile photo customisation](/Milestone4/Milestone4/screenshots/22-customisation.png)

*Interactive circular profile photo crop.*

The profile photo editor allows users to reposition an uploaded image, adjust zoom, reset the crop and inspect a circular avatar preview before applying or cancelling the crop. This gives users control over how their profile image is framed.

---

### 23 – Profile cover customisation

![Profile cover customisation](/Milestone4/Milestone4/screenshots/23-customisation.png)

*Interactive profile cover crop.*

The cover editor provides a wide banner crop with image repositioning, zoom, reset and a live preview. Users can review the selected composition before applying or cancelling the crop, allowing them to personalise their profile cover.

---

### 24 – Workspace background customisation

![Workspace background customisation](/Milestone4/Milestone4/screenshots/24-customisation.png)

*Interactive workspace background crop.*

The workspace background editor provides a landscape crop, repositioning, zoom, reset and a preview before applying or cancelling the crop. This supports a personalised workspace appearance while allowing the user to choose the visible portion of the image.

## Package and release notes

See the root [`README.md`](../README.md), [`requirements.txt`](../requirements.txt), `START_HERE.md`, `INTEGRATION_NOTES.md` and `validation/` in the integrated source package. Direct dependencies are listed in the supplied requirements; record `pip freeze` from each verified runtime for exact resolved versions. Preserve the final presentation, knowledge-bank CSVs and actual taught export as separate submission assets.

**Final verification boundaries:** The original CPU Docker run and Copilot dashboard observations are historical evidence; the matched before/after local API evaluation is now documented with 440 recorded responses and supporting evidence. This documentation revision does not rerun Docker, CUDA, GGUF or translation. Full GPU factual accuracy, complete model-mode benchmarks, production data integrations and a matching final PDF/video remain unverified. The reconstructed 668-row CSV is not a recovered database export. Keep these distinctions in the final evaluation.

**Submission security:** keep `.env`, secrets, tokens, database files, private user data and model caches out of GitHub. Use authorized test accounts; do not expose a demo with default credentials to the public internet.
