# FreightQuote AI

### Agentic AI for Maritime Freight Pricing and Route Optimization

FreightQuote AI is an AI-assisted web platform for maritime freight quotation, route planning and operational risk review. A coordinated set of AI agents evaluates each shipment for route, weather, price, customs compliance and margin, while an AI Copilot answers operational and domain questions. Decisions with financial or compliance risk are routed to a human approver.

Developed as part of the Infosys Springboard Internship programme.

**Quick links:** [Overview](#overview) · [Highlights](#project-highlights) · [Milestones](#milestones) · [Capabilities](#capabilities) · [Live Monitoring](#live-monitoring-engine) · [AI Copilot](#ai-copilot) · [Knowledge Graph](#knowledge-graph) · [Architecture](#architecture) · [Algorithms](#algorithms-and-formulas) · [Database](#database-architecture) · [API](#api-reference) · [Security](#security-architecture) · [Deployment](#deployment) · [Evaluation](#evaluation) · [Team](#team)

---

## Overview

### Problem statement

A freight quotation depends on several factors that are normally reviewed in separate tools: route distance, port congestion, weather conditions, carrier performance, fuel and port costs, customs documentation and target margin. Reviewing them separately slows quotation, and issues such as a missing customs document or an approaching storm are often found only after a commitment has been made.

### Solution

FreightQuote AI combines these checks in a single application. When a quote is requested, a pipeline of agents analyses the shipment and produces a price, a risk assessment and a recommended decision. Higher-risk quotes are placed in an approval queue, and every significant action is recorded in an audit log.

### Summary

| | |
|---|---|
| **Users** | Admin, Operations Manager, Freight Broker, Auditor, Customer |
| **Deployment** | Google Colab (T4 GPU) or Docker in FULL, LITE and OFF modes |
| **Core technology** | Python, FastAPI, SQLite, LangGraph, Qwen2.5, NLLB-200 |

---

## Project Highlights

- **Seven-stage quote pipeline** built as a LangGraph graph, with conditional re-planning when the weather on the chosen route is rated High.
- **Real sea routing.** Routes follow water only, using Dijkstra's algorithm over a land-masked grid with named chokepoints such as Suez, Panama, Malacca and Hormuz.
- **Five live watchers** that review the whole fleet every 60 seconds, or sooner when an event occurs, and raise tickets with owners and due times.
- **Human-in-the-loop approvals.** Risky items follow an ordered approval chain with a four-eyes rule, automatic escalation of overdue items, and an audit log.
- **AI Copilot with four answer paths:** read-only SQL, hybrid retrieval with sources, admin-taught answers, and an honest "I do not know" that is logged for teaching.
- **Digital Twin** that runs the real agents on a private copy of the database, so what-if scenarios never touch live data.
- **Monte Carlo simulators** that report P10, P50 and P90 ranges instead of a single estimate.
- **Hardware-adaptive models.** The Qwen2.5 model size is chosen from the available GPU memory, with FULL, LITE and OFF modes for Docker.
- **Multilingual** questions and documents through NLLB-200, with 35 languages available.

---

## Milestones

| Milestone | Scope | Link |
|---|---|---|
| Milestone 1 | Authentication module | [Milestone1](Milestone1/) |
| Milestone 2 | Login and registration, profile page, five-role access control, admin dashboard, more Copilot questions, redesigned interface | [Milestone2](Milestone2/) |
| Milestone 3 | Hybrid RAG builder notebook, simulators and the milestone presentation | [Milestone3](Milestone3/) |
| Milestone 4 | Docker deployment with FULL, LITE and OFF modes, Copilot teaching and tuning, final README and presentation | [Milestone4](Milestone4/) |


## Capabilities

**Quotation and pricing.** Quotes are generated from origin, destination, cargo, weight, HS code, customer and the documents submitted. Pricing uses a RandomForest model combined with fuel, port and operating costs. Quotes above USD 50,000 require administrator approval.

**Specialised agents.** Six agents each have a dedicated page, a run view and a Simulator tab.

| Agent | Function |
|---|---|
| Route AI | Compares routes and reviews port congestion and canal choices |
| Spot Quotes | Prices a shipment and runs the full quote pipeline |
| Carriers | Scores and ranks carriers and flags risk |
| Weather Risk | Monitors wind, waves and storms near ports and vessels |
| Margin | Checks quote margins against the target |
| Customs | Validates HS-code rules, holds and required documents |

A new quote passes through seven stages: route, weather, re-planning when required, pricing, customs, margin, and finally documents and alerts.

**Simulators.** Each agent can be tested with adjustable assumptions, such as a route disruption, a storm, a carrier outage, a customs hold or a change in fuel price. Results are shown as a range of likely outcomes rather than a single estimate.

**Additional modules.** Command Center with a live fleet map, Data Feed Center for CSV, XLSX and JSON uploads, Digital Twin for what-if analysis on a private copy of the data, PDF reports, notifications, translation into multiple languages, and all times shown in Indian Standard Time.

### Route optimization methodology

Routes are computed on water only. The sea network is a land-masked grid of 1-degree cells, with named chokepoints (Suez, Panama, Malacca, Hormuz, Bosphorus and others) that can be closed. Distances use the Haversine formula and the shortest path is found with Dijkstra's algorithm.

1. The origin and destination ports are matched to the nearest sea entry point. River and bay ports such as Hamburg or Houston use a defined access point.
2. Dijkstra's algorithm finds the shortest water path, and alternative routes are generated for comparison.
3. Closed chokepoints and active storm circles can be excluded, so the planner steers around them.
4. Distance is summed along the path in nautical miles, and transit time is estimated at 14 knots plus port dwell time.

### Digital Twin methodology

The Digital Twin answers "what would happen if" without touching live data.

1. A private copy of the live database is created for the scenario.
2. One or several shocks are applied to the copy, for example a storm, a fuel price move, a carrier outage, a customs hold or a route closure.
3. The same agents and the same decision engine used in production run on the copy. There is no separate model or hand-written shortcut.
4. The page shows the difference in fleet health, the per-agent scores and the tickets that would be raised, together with the money impact and its uncertainty range.
5. Mitigations are ranked, scenarios can be saved and compared, and a chosen mitigation can be sent to the approval queue.

The uncertainty ranges come from Monte Carlo simulation. Each simulator exposes adjustable parameters: route (freight rate and delay cost), quote (fuel move and carrier-rate move), weather (wind speed and storm radius), customs (hold rate and dwell days) and carrier (spare capacity and cost increase).

![Digital Twin 1](Screenshots/digital%20-twin%20-1.png)

*Figure 1. Digital Twin, first view.*

![Digital Twin 2](Screenshots/digital-twin-2.png)

*Figure 2. Digital Twin, second view.*

![Digital Twin 3](Screenshots/digital%20twin%203.png)

*Figure 3. Digital Twin, third view.*

---

## Live Monitoring Engine

A background worker runs the live monitoring so the web server and the language models are never slowed down by it.

| Setting | Default | Meaning |
|---|---|---|
| Tick | 5 seconds (`LIVE_TICK_SEC`) | Simulated vessels move and events are collected |
| Scheduled cycle | 60 seconds (`LIVE_CYCLE_SEC`) | All five watchers run and a fleet decision is stored |
| Event cycle | At least 12 seconds after the last cycle | A new event, such as a storm or a new quote, triggers an early cycle |
| Feed polling | 60 seconds (`FEED_SEC`) | External data is fetched in its own thread so a slow API never stalls the engine |
| Maintenance | Every 120 ticks | Housekeeping tasks |

**The five watchers**

| Watcher | What it checks | Score (0 to 100) |
|---|---|---|
| Route watcher | Ports with congestion index of 4 or more, and delayed shipments | `100 - min(60, 3 x congested ports + 0.5 x delayed shipments)` |
| Weather watcher | Vessels currently in High-risk weather | `100 - min(90, high-risk vessels / vessels x 400)` |
| Customs watcher | Shipments on customs hold; clears a hold when no document is missing | `100 - min(70, 2 x holds still open)` |
| Quote watcher | Quotes waiting for approval or on hold | `100 - min(60, 3 x quotes waiting)` |
| Anomaly watcher | Unusual quotes found with Isolation Forest | `max(0, 100 - flagged quotes / all quotes x 250)` |

**Fleet health and tickets.** The fleet health score is the average of the five watcher scores. A score below 60 is labelled High risk, 60 to 79 Medium and 80 or more Low. Each watcher can raise tickets with a severity of Critical, Warning or Info. The Command Center shows the open count, the critical count, tickets waiting for approval and overdue items. An open ticket whose due time has passed is escalated: its severity becomes Critical, the detail is prefixed with `OVERDUE:`, it is reassigned to the Operations Manager, a new due time 24 hours later is set and a notification is sent.

![Command Center agents](Screenshots/command%20center%20agent.png)

*Figure 4. Command Center Agents tab with the live agent timeline.*

![Command Center anomalies](Screenshots/command%20center%20anomalies.png)

*Figure 5. Command Center Anomalies tab showing quotes flagged by the Isolation Forest.*

---

---

## Application Walkthrough

The screenshots below show the application running with demonstration data.

### Authentication and access control

Access is controlled by role and enforced on the server. Passwords are stored as PBKDF2 hashes, sessions use secure HttpOnly cookies, and repeated failed logins trigger progressively longer lockouts.

![Login page](Screenshots/01.png)

*Figure 6. Login page with the demo-account options.*

### Dashboard and freight pages

After signing in, each role sees a dashboard and only the pages its role allows. The freight pages are built around the six agents, and each agent page has a Simulator tab for what-if analysis.

![Dashboard](Screenshots/dash-board-03.png)

*Figure 7. Dashboard with the key figures for the signed-in role.*

![Spot Quotes](Screenshots/spot-quotes.png)

*Figure 8. Spot Quotes agent, where shipment details are entered and a quote is generated.*

![Route AI simulator](Screenshots/route%20ai%20simulator.png)

*Figure 9. Route AI Simulator tab with adjustable assumptions and the resulting cost range.*

![Carriers](Screenshots/carriers.png)

*Figure 10. Carriers agent with the carrier ranking and risk indicators.*

![Weather Risk](Screenshots/weather%20risk.png)

*Figure 11. Weather Risk agent showing wind, wave and storm conditions.*

![Margin](Screenshots/Margin.png)

*Figure 12. Margin agent comparing quote margins with the target.*

### Approvals and governance

The Approvals page has five tabs: Awaiting approval, All open tickets, Request approval, Who approves what, and Decisions and audit trail. An Admin can edit the autonomy policy, which decides for each kind of action whether the agent may act on its own (auto) or must wait for a person (approval).

![Approvals page](Screenshots/approval-page.png)

*Figure 13. Approvals page listing items that wait for a human decision.*

![Request approval](Screenshots/request%20approval.png)

*Figure 14. Request approval tab, where a user asks for a decision and an approval chain is created.*

![Autonomy policy](Screenshots/autonomy%20policy.png)

*Figure 15. Autonomy policy page, where an Admin sets each action to auto or approval.*

### Data, reports and profile

![Data Feed Center](Screenshots/data%20feed%20center.png)

*Figure 16. Data Feed Center for uploading CSV, XLSX and JSON files, with validation and a rejection report.*

![Reports](Screenshots/report.png)

*Figure 17. Reports page with PDF reports built from current data.*

![My Profile](Screenshots/my%20profile.png)

*Figure 18. My Profile page with profile details and personal settings.*

### Administration

The Admin area includes the runtime status, the GPU and model status, the decision history and system checks.

![Admin dashboard](Screenshots/admin-1.png)

*Figure 19. Admin dashboard.*

![GPU and models](Screenshots/gpu%20and%20model.png)

*Figure 20. GPU and models page showing the status of the language, translation and retrieval models.*

---

## AI Copilot

The Copilot classifies each question and answers it with the most suitable method.

| Question type | Method | Example |
|---|---|---|
| Operational data | Read-only, parameterised database query, so figures come from real records | "Which quotes need approval?" |
| Policy and domain knowledge | Knowledge-base search with source citations | "What is the demurrage policy?" |
| Previously taught questions | Exact answer saved by an administrator | Saved question and answer pairs |
| Unknown | The Copilot states that it does not know and logs the question for later teaching | Any question outside the above |

Knowledge-base search combines keyword matching and embedding search, merges the rankings and then reranks the results with a cross-encoder.

### Copilot architecture

```mermaid
flowchart TD
    Q[User question] --> L[Language detection and translation to English]
    L --> T{Taught answer matches?}
    T -- yes --> TA[Return taught answer]
    T -- no --> R{Data question?}
    R -- yes --> S[Rule-based SQL builder: read-only, whitelisted tables, bound parameters]
    S --> X[Real rows, with chart or table]
    R -- no --> H[Hybrid retrieval over the knowledge base]
    H --> G[Qwen2.5 writes the answer from the retrieved text and agent results]
    G --> C[Answer with sources]
    S --> E[LLM explains the rows]
    TA --> O[Translate back, stream the answer]
    X --> O
    E --> O
    C --> O
    H -. nothing relevant .-> U[I do not know: question logged]
```

1. **Language handling.** The question language is detected and, if needed, translated with NLLB-200. The answer is translated back into the user's language.
2. **Taught answers first.** If an administrator has taught an exact answer for the question, it is returned straight away. This works in every runtime mode.
3. **SQL path.** Operational questions such as counts, top or bottom N, averages, totals, group-by and ID lookups are turned into read-only, parameterised queries on a fixed list of tables and columns. The real rows are returned, and the language model only explains them, so numbers are never invented.
4. **Hybrid retrieval path.** Policy and domain questions search the knowledge base as described below, and the answer shows its sources.
5. **Response generation.** Qwen2.5 writes the answer and it is streamed to the page. The server reports the response time and the generation speed in tokens per second.
6. **Unknown questions.** If nothing is found, the Copilot says so and logs the question. The Copilot insights page lists these by how often they were asked, so an administrator knows what to teach next.

**Hybrid retrieval**

| Step | Detail |
|---|---|
| Chunking | Sentence-aware chunks of about 700 characters with 90 characters of overlap |
| Keyword search | Okapi BM25 with `k1 = 1.5` and `b = 0.75` |
| Semantic search | `sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2` embeddings (384 dimensions), stored with the chunks in SQLite |
| Rank fusion | Reciprocal Rank Fusion: `score(d) = sum of 1 / (60 + rank)` over the two rankings |
| Reranking | Cross-encoder `cross-encoder/ms-marco-MiniLM-L-6-v2` on the fused results |
| Evaluation | Built-in recall@1, recall@3 and MRR check for each retrieval mode |

If the embedding model or the reranker is not loaded, search continues with the methods that are available.

### Teach Copilot

![Teach Copilot](Screenshots/teach%20question.png)

*Figure 21. Teach Copilot page showing taught-question progress.*

---

## Knowledge Graph

The Command Center includes a live knowledge graph that shows how the agents, their tickets and the affected entities connect.

- **Structure.** Three levels: agent, ticket type, and entity. For example, the Weather watcher links to the "reroute" ticket type, which links to the vessel that needs rerouting.
- **Source.** The graph is built from the agents' open tickets, so it always reflects the current state of the fleet. If there are no open tickets, it says so.
- **Interaction.** Clicking an entity opens its detail view with master data, relations (for example a shipment's origin port, destination port and carrier) and every ticket raised against it.
- **Entities.** Shipments, vessels, ports and quotes, described by one shared entity module that also feeds the detail drawer and the Copilot.

The Entity explorer tab in the Command Center shows the same facts for a selected entity.

![Knowledge graph](Screenshots/knowledge%20%20graph.png)

*Figure 22. Live knowledge graph linking agents, ticket types and entities.*

---

## Architecture

```mermaid
flowchart LR
    B[Browser] --> A[FastAPI server]
    A --> S[Authentication and role checks]
    A --> P[Quote pipeline: LangGraph agents]
    A --> C[AI Copilot]
    A --> D[(SQLite)]
    P --> D
    C --> Q[Database queries]
    C --> R[Knowledge-base search]
    C --> T[Taught answers]
    C --> M[Qwen2.5 and NLLB-200]
    Q --> D
    T --> D
```

### Technology stack

| Component | Implementation |
|---|---|
| Server | Python, FastAPI, Uvicorn |
| Database | SQLite in WAL mode |
| Agent orchestration | LangGraph, with a plain sequential fallback if it is not installed |
| Language model | Qwen2.5-Instruct. Selected from GPU memory: 7B or 3B at 22 GB or more, 3B or 1.5B at 8 GB or more, 1.5B or 0.5B below that. `LLM_MODEL` overrides the choice |
| Model precision | bfloat16 on GPUs with compute capability 8 or higher, float16 otherwise (for example the Colab T4) |
| Speculative decoding | A Qwen2.5-0.5B draft model is used only with the 3B model on 8 GB or more, and only if it measures at least 1.15 times faster |
| Translation | NLLB-200, default `facebook/nllb-200-distilled-600M` (`NLLB_MODEL`), 35 languages |
| Embeddings | `sentence-transformers/paraphrase-multilingual-MiniLM-L12-v2`, 384 dimensions |
| Sparse retrieval | Okapi BM25 (own implementation) |
| Dense retrieval | Semantic embeddings stored in SQLite. The separate RAG Builder notebook builds its indexes with FAISS |
| Rank fusion | Reciprocal Rank Fusion with constant 60 |
| Reranking | `cross-encoder/ms-marco-MiniLM-L-6-v2` |
| Predictive ML | scikit-learn Random Forest regression (freight price) and classification (port congestion) |
| Anomaly detection | Isolation Forest |
| Route optimization | Dijkstra (SciPy) on a land-masked water grid, with Haversine distance |
| Simulation | Monte Carlo with NumPy |
| Real-time updates | Server-Sent Events (`/api/stream`) for the live page and Copilot streaming |
| Authentication | PBKDF2-SHA256, JWT in HttpOnly cookies, role-based access control |
| Reports and documents | ReportLab, pdfplumber |
| Visualization | Apache ECharts and Leaflet, bundled locally |

### Data sources

| Source | Used for |
|---|---|
| Simulated operational data | Shipments, vessels, ports, carriers, customers, customs rules and quotes are generated demonstration records. Real use needs live AIS and carrier-rate feeds |
| Synthetic training data | The pricing model trains on the `freight_rates` table when it has at least 300 rows, otherwise on a generated set of 4,000 rows. The congestion model trains on 3,000 generated rows |
| Open-Meteo | Live weather and marine conditions, cached in the database. Cached port rows and simulated storms are used when the API is unavailable |
| Knowledge-base documents | A built-in policy pack for freight, documents uploaded by users, taught answers, and chunks imported from the RAG Builder notebook |
| Uploaded files and feeds | CSV, XLSX and JSON files, URL feeds and an API push endpoint in the Data Feed Center, with validation and a rejection report |

The built-in policy text is illustrative and written for the demonstration. Replace or extend it with your own documents before any real use.

### Project structure

Repository layout:

```text
Milestone1/      Authentication module
Milestone2/      Milestone 2 work and screenshots
Milestone3/      Milestone 3 work
Milestone4/      Docker deployment and final updates
Screenshots/     Images used in this document
LICENSE          MIT License
README.md        This document
```

---

## Multi-Agent Workflow

```mermaid
flowchart TD
    REQ[Quote request] --> RT[1 Route agent]
    RT --> WX[2 Weather agent]
    WX --> HR{High weather risk and an alternative route exists?}
    HR -- yes, once --> RP[3 Re-plan: choose another route] --> WX
    HR -- no --> PR[4 Pricing agent]
    PR --> CU[5 Customs agent]
    CU --> MG[6 Margin agent]
    MG --> DOC[7 Document agent: Bill of Lading and Packing List PDFs]
    DOC --> AL[Alert agent]
    AL --> DEC{Decision}
    DEC -- documents missing or risk above 0.7 --> HOLD[On Hold]
    DEC -- price above 50,000 USD or margin below 10 percent --> PEND[Pending Approval]
    DEC -- otherwise --> APP[Approved]
    PEND --> CH[Approval chain]
```

| Agent | Input | Output |
|---|---|---|
| Route | Origin, destination, cargo | Chosen route, distance, transit days, congestion level (0 to 3), alternatives, top three carriers |
| Weather | Five points sampled along the route | Risk level, wind, waves, delay probability |
| Re-plan | A High weather rating | A different route that avoids the problem area, tried once |
| Pricing | Distance, weight, cargo type, congestion | Base freight price, fuel cost, port fees |
| Customs | HS code, documents provided | Missing documents, duty, restricted-goods flag, Hold or Ready status |
| Margin | Pricing result, customer tier, credit risk | Final price and margin |
| Document | Quote details | Bill of Lading and Packing List as PDFs |
| Alert | All results | Actions such as quote approval, margin review or reroute |

**Approval workflow.** A ticket that needs a person gets an ordered chain of steps. Each step names a role, and the next step opens only after the previous one is approved.

- Quote approvals and margin reviews need an Operations Manager and then an Admin. Reroutes and quote holds need an Operations Manager. Any other Critical item defaults to an Operations Manager and then an Admin, unless an Admin set the chain by hand.
- **Four-eyes rule:** nobody can approve a request they raised, and nobody can approve two steps of the same ticket.
- Rejecting any step rejects the whole ticket.
- Quotes above USD 50,000 need Admin approval, and a margin below 10 percent triggers a review.
- Overdue open tickets are escalated automatically to the Operations Manager, as described in the Live Monitoring Engine.

---

## Pricing and Machine Learning Methodology

| Model | Type | Inputs | Output |
|---|---|---|---|
| Freight price | Random Forest regressor, 100 trees | Distance (nm), cargo weight (t), cargo type, congestion level | Base freight cost in USD |
| Port congestion | Random Forest classifier, 100 trees | Port congestion index, average dwell days, month, weekday, cargo type | Congestion level from 0 to 3 |
| Quote anomaly | Isolation Forest, contamination 0.06 | Price to base-cost ratio, margin, fuel share | Flag for quotes that look unusual |

The price model is trained with an 80/20 split, and its R squared and RMSE are stored in the `ml_models` table and shown in the Admin pages. It trains on the `freight_rates` table when that has at least 300 rows. Until real rates are supplied, a generated dataset of 4,000 rows is used, so prices are demonstrative. The anomaly watcher needs at least 30 quotes before it runs.

---

## Algorithms and Formulas

All formulas below come from the application code.

**1. Fleet health score**

- Formula: `health = mean(score of each watcher)`, where each watcher score is between 0 and 100 (see the Live Monitoring Engine table).
- Label: below 60 is High risk, 60 to 79 is Medium, 80 or more is Low.
- Output: one number from 0 to 100 on the Command Center, stored with every decision.
- Purpose: a single view of how healthy the fleet is right now.

**2. Ticket counts**

- Open: tickets with status `open`. Critical: open tickets with severity Critical. Waiting for approval: status `proposed`. Warning and Info are counted the same way by severity.
- Overdue: an open ticket whose due time is earlier than now. It is escalated to Critical, reassigned to the Operations Manager and its due time is moved 24 hours ahead.
- Purpose: show the workload and the urgency of items waiting for people.

**3. Monitoring cycle counter**

- A tick happens every 5 seconds and increases the tick counter. A cycle runs every 60 seconds, or earlier if an event occurs and at least 12 seconds have passed, and increases the cycle counter. Each cycle gets an id like `1217-143005-sche` (date, time and trigger).
- Purpose: the Admin runtime page shows ticks and cycles so you can see the engine is alive.

**4. Freight quotation price**

```text
base       = RandomForest(distance_nm, weight_t, cargo_type, congestion_level)
fuel       = base x fuel_pct                       (default 12 percent)
port_fees  = 350 + 80 x congestion_level
operating  = 0.15 x base
duty_cost  = base x duty_pct / 100 x 0.1
total_cost = base + fuel + port_fees + operating + duty_cost
price      = total_cost / (1 - target_margin)
```

- Output: the quoted price in USD.

**5. Profit margin**

```text
target_margin = 0.20 + tier_adjustment + 0.02 (if customer credit risk > 0.3)
tier_adjustment: Platinum -0.02, Gold 0, Silver +0.02, Bronze +0.04
margin_pct    = (price - total_cost) / price x 100
```

- A margin below 10 percent is flagged for review. The margin agent score is `min(100, margin_pct x 4)`.

**6. Combined shipment risk score**

```text
risk = 0.40 x weather_risk + 0.30 x customs_risk + 0.30 x (congestion_level / 3)
weather_risk = highest rating along the route (High 1.0, Medium 0.5, Low 0.12)
customs_risk = min(1, 0.12 + 0.35 x restricted + 0.18 x missing_documents)
```

- Decision: On Hold if customs status is Hold or `risk > 0.7`. Pending Approval if `price > 50,000` or `margin < 10`. Otherwise Approved. Customs status is Hold when any document is missing or customs risk is above 0.6.
- The weather agent also reports a delay probability: `min(0.95, 0.6 x weather_risk + wind / 60)`.

**7. Route distance and optimization**

```text
a = sin^2((lat2 - lat1) / 2) + cos(lat1) x cos(lat2) x sin^2((lon2 - lon1) / 2)
distance_nm = 2 x 3440.065 x asin(sqrt(a))
route_nm = sum of the leg distances along the Dijkstra shortest water path
transit_days = route_nm / (14 x 24) + 0.5 x origin_dwell_days + 0.5 x destination_dwell_days
```

- The path is the shortest one on the land-masked water grid, avoiding closed chokepoints and, if requested, active storms.

**8. Carrier scoring**

```text
score = rating / 5 x 40 + on_time_pct x 0.4 - avg_cost_index x 12 - 8 (if risk level is High)
```

- The three highest scores are suggested for the lane. The carrier simulator re-ranks alternatives by rating, on-time percentage, cost index and risk when a carrier is removed.

**9. Monte Carlo simulation**

- Each simulator draws many random scenarios around the chosen assumptions and reports the P10, P50 and P90 outcomes, together with VaR 95 (the 95th percentile of loss) and CVaR 95 (the average of the worst 5 percent). Fan charts, tornado charts and two-factor heat maps show which inputs matter most.
- Fixed random seeds keep results repeatable: seed 42 in the scenario simulators, and seed 11 with 1,500 draws in the Monte Carlo panels on the agent pages.
- Assumptions per simulator:

| Simulator | Key assumptions |
|---|---|
| Route | Speed 14 knots, cost 0.012 USD per tonne per nautical mile scaled by the fuel slider, delay cost 120 USD per day |
| Quote | Win probability `0.45 x exp(-elasticity x price change)`, 15 percent demand variance |
| Carrier | On-time reliability shift of -20 to +10 points, one point is 0.08 days, 10 percent variance |
| Weather | Delay days `0.25 x (wind - 12)`, capped at 7 days and multiplied by storm duration, 20 percent variance |
| Customs | Extra dwell days times storage cost, scaled by inspection rate, 15 percent variance |

**10. LLM generation throughput**

```text
tokens_per_second = generated_tokens / elapsed_seconds
```

- Measured on every language-model call and shown in System check and in the Copilot response details.

**11. Human approval and escalation thresholds**

| Rule | Threshold |
|---|---|
| Quote needs Admin approval | Price above 50,000 USD |
| Quote needs review | Margin below 10 percent |
| Quote is put On Hold | Missing customs documents, or shipment risk above 0.7 |
| Route is re-planned | Weather rating High, one retry, only if an alternative exists |
| Approval chain | Quote approval and margin review: Operations Manager, then Admin. Reroute and quote hold: Operations Manager |
| Overdue ticket | Escalated to Critical and reassigned to the Operations Manager, due time moved 24 hours ahead |
| Account lockout | 3 wrong passwords lock for 5 minutes, 4 for 15 minutes, 5 lock until an Admin unlocks |

---

## Database Architecture

SQLite in WAL mode holds everything. The main groups of tables are:

| Group | Tables |
|---|---|
| Accounts and security | `app_users`, `otp`, `otp_policy`, `resets`, `reset_grants`, `revoked_before`, `user_prefs`, `user_scope` |
| Freight data | `shipments`, `vessels`, `ports`, `carriers`, `customers`, `freight_quotes`, `quote_requests`, `freight_rates`, `customs_rules`, `shipment_docs`, `weather_risks`, `wx_live`, `ais_map` |
| Agents and tickets | `agent_runs`, `agent_actions`, `approval_steps`, `ticket_comments`, `decisions`, `live_events`, `live_state`, `alerts`, `audit_log` |
| Copilot and knowledge | `copilot_taught`, `copilot_unanswered`, `copilot_log`, `copilot_chats`, `chat_history`, `copilot_feedback`, `kb_chunks`, `tr_cache` |
| Data feeds | `feed_log`, `feed_rejects`, `feed_urls`, `feed_idem`, `real_feed` |
| Models and scenarios | `ml_models`, `ml_metrics`, `twin_scenarios` |

The code base also contains tables for a sister franchise application, which FreightQuote AI does not use.

```mermaid
erDiagram
    PORTS ||--o{ SHIPMENTS : "origin and destination"
    CARRIERS ||--o{ SHIPMENTS : carries
    SHIPMENTS ||--o| VESSELS : tracked_as
    SHIPMENTS ||--o{ SHIPMENT_DOCS : has
    CUSTOMERS ||--o{ QUOTE_REQUESTS : submits
    QUOTE_REQUESTS ||--|| FREIGHT_QUOTES : produces
    CUSTOMS_RULES ||--o{ QUOTE_REQUESTS : "checked by HS chapter"
    AGENT_RUNS }o--|| DECISIONS : "same cycle id"
    AGENT_ACTIONS ||--o{ APPROVAL_STEPS : "approval chain"
    AGENT_ACTIONS ||--o{ TICKET_COMMENTS : discussed_in
    COPILOT_TAUGHT ||--o{ KB_CHUNKS : "also indexed as"
```

---

## API Reference

The most important endpoints are listed here. All `/api/` routes need a signed-in session unless noted. The capability column shows the permission the role must have.

| Method and path | Purpose | Access |
|---|---|---|
| `POST /api/login`, `/api/register`, `/api/logout` | Sign in, create an account, sign out | Public |
| `POST /api/forgot/identify`, `/api/forgot/question`, `/api/forgot/verify_answer`, `/api/forgot/request_otp`, `/api/forgot/verify_otp`, `/api/reset` | Password recovery with security question or email OTP | Public |
| `GET /api/me`, `/api/pulse`, `/api/stream` | Current user, live status, server-sent live updates | Signed in |
| `GET /api/page/{pid}` | Content of a menu page | Role must have the page |
| `GET /api/detail/{id}` | Detail view for a shipment, vessel, port or quote | Signed in |
| `POST /api/freight/quote` | Run the seven-stage quote pipeline | `quote` |
| `POST /api/freight/storm`, `/api/freight/reroute` | Inject a storm, apply a reroute | `admin`, `approve` |
| `POST /api/freight/attach`, `/api/freight/readdoc` | Attach a document, read a PDF or TXT | `resolve`, signed in |
| `POST /api/approval/request`, `/api/approval/chain` | Request a decision, set an approval chain | `view`, `admin` |
| `POST /api/ticket/{id}/{action}` | Approve, reject, resolve or comment on a ticket | Approval rules |
| `POST /api/run_cycle`, `/api/run_agent` | Run a monitoring cycle or one agent | `run` |
| `POST /api/sim/run` | Run a simulator | `view` |
| `POST /api/twin/run`, `/api/twin/compare`, `/api/twin/propose` | Digital Twin scenarios | `view` |
| `POST /api/feed/upload`, `/api/feed/url`, `/api/ingest/{table}` | Upload files, add a URL feed, push rows with an API key | `feeder`, or `X-API-Key` for ingest |
| `POST /api/copilot` | Ask the Copilot (streamed response) | Signed in |
| `POST /api/copilot/teach`, `/api/copilot/teach/import`, `GET /api/copilot/insights` | Teach answers, bulk import, routing statistics | `admin` |
| `POST /api/kb/upload`, `/api/kb/search`, `/api/kb/eval` | Knowledge base upload, search and evaluation | Signed in |
| `GET /api/report/{id}`, `POST /api/report/email` | Download or email a PDF report | Signed in |
| `POST /api/user/role`, `/api/user/approve`, `/api/user/unlock`, `/api/user/deactivate` | User administration | `admin` |
| `GET /api/audit.csv`, `/api/backup` | Export the audit log, back up the database | `admin` |
| `POST /api/gov/purge`, `/api/gov/retention`, `/api/gov/dsar` | Data retention and data-subject requests | `admin` |
| `GET /api/health` | Health check | Public |

---

## Security Architecture

| Area | Implementation |
|---|---|
| Passwords | PBKDF2-SHA256 with a random salt and 120,000 iterations |
| Sessions | Signed JWT in an HttpOnly cookie, SameSite Lax, 10-hour lifetime, Secure flag over HTTPS. The signing secret is generated once and stored with restricted permissions unless supplied in `JWT_SECRET_KEY` |
| Lockout | 3 failed attempts lock for 5 minutes, 4 for 15 minutes, and 5 lock the account until an Admin unlocks it |
| Registration | Customers are active immediately. Other roles stay pending until an Admin approves them. Admin cannot be chosen publicly |
| Recovery | Security question and optional email one-time password |
| Authorization | Menu-level access per role, plus capability checks on the server for every action (view, resolve, approve, run, feeder, admin, quote) |
| Transport and headers | Content Security Policy, frame and permission headers |
| Abuse protection | Per-IP rate limits on login and other write routes |
| Errors | A global handler returns a clean JSON error and never exposes tracebacks |
| Monitoring | Request ids, a rotating JSON access log and Prometheus-style metrics, protected by `METRICS_TOKEN` |
| Audit | Every significant action is written to `audit_log` and can be exported as CSV |
| Privacy | PII inventory, masking, retention purge, and data-subject export and erase requests |

---

## Deployment

### Google Colab

1. Open `FreightQuote_AI_T4_Colab_Fixed.ipynb` (Colab link: _to be added_).
2. Select **Runtime → Change runtime type → T4 GPU**.
3. Choose **Run all**. The final cell prints the link to the application. Sign-in is available while the models load.
4. Allow Google Drive access when prompted so the database is backed up and restored after a runtime reset.

Optional Colab secrets: `EMAIL_ID` and `EMAIL_PASSWORD` for email OTP and emailed reports, `HF_TOKEN` for faster model downloads, and `SLACK_WEBHOOK_URL`, `TEAMS_WEBHOOK_URL` and `TWILIO_*` for alerts.

### Docker

| Mode | Environment | Behaviour |
|---|---|---|
| **FULL** | NVIDIA GPU with sufficient memory | Full language and translation models |
| **LITE** | Smaller GPU or CPU only | Lighter, quantized models |
| **OFF** | Local models disabled | Database answers, taught answers and keyword search remain available |

```bash
# CPU / LITE
docker compose -f app/docker-compose.cpu-lite.yml up --build

# Default
docker compose -f app/docker-compose.yml up --build

# GPU (requires NVIDIA drivers and container runtime)
docker compose -f app/docker-compose.gpu.yml up --build
```

Copy `app/.env.example` to `.env` and provide your own values. Do not commit real credentials.


### Hardware requirements

| Resource | Requirement |
|---|---|
| GPU (Colab or FULL mode) | NVIDIA GPU. A T4 with 16 GB is enough for the 3B model. 22 GB or more allows the 7B model. Below 8 GB the 1.5B or 0.5B model is used |
| CPU-only (LITE or OFF mode) | Runs without a GPU. Local language models are lighter in LITE and disabled in OFF |
| RAM | _minimum to be added after measurement_ |
| Storage | _to be added: model downloads, database and Docker image size_ |
| Browser | A current Chrome, Edge or Firefox |

### Configuration reference

Variables can be set as Colab secrets or in the Docker `.env` file.

| Variable | Purpose | Required |
|---|---|---|
| `HF_TOKEN` | Faster, authenticated Hugging Face downloads | Optional |
| `JWT_SECRET_KEY` | Signing key for sessions. A random key is created if missing | Optional |
| `ADMIN_EMAIL_ID`, `ADMIN_PASSWORD` | Admin account. Demo mode falls back to the demo admin | Optional in demo, set for production |
| `DEMO_MODE` | `1` shows demo accounts on the sign-in page, `0` is production mode | Optional |
| `EMAIL_ID`, `EMAIL_PASSWORD` | Gmail app password for email OTP and emailed reports | Optional |
| `SLACK_WEBHOOK_URL`, `TEAMS_WEBHOOK_URL`, `TWILIO_SID`, `TWILIO_TOKEN`, `TWILIO_FROM`, `ALERT_SMS_TO`, `ALERT_EMAIL_TO` | Chat, SMS and email alerts | Optional |
| `LLM_MODEL`, `NLLB_MODEL` | Override the language or translation model | Optional |
| `LIVE_TICK_SEC`, `LIVE_CYCLE_SEC`, `FEED_SEC` | Monitoring timings (defaults 5, 60 and 60 seconds) | Optional |
| `INGEST_KEY` | API key for `POST /api/ingest/{table}` | Generated if missing |
| `PERSIST_DIR`, `DRIVE_DB_DIR`, `KB_DRIVE_DIR`, `DB_BACKUP_EVERY` | Where the database and knowledge base are stored and backed up | Optional |
| `METRICS_TOKEN` | Protects the metrics endpoint | Optional |
| `RATE_LIMIT_OFF` | Set to `1` to switch off rate limits during testing | Optional |
| `NGROK_AUTHTOKEN` | Adds an ngrok link as a fallback to the Colab proxy link | Optional |

### Error handling and fallbacks

| Situation | What happens |
|---|---|
| A model is slow to load or fails | Each model loads in the background and reports its state (pending, downloading, loading, ready or error) in System check. The rest of the app keeps working, and the language model tries a smaller size if a larger one fails |
| No GPU available | The app reports that no CUDA GPU is present. In Docker the LITE and OFF modes cover this case |
| Embedding or reranker not loaded | Retrieval continues with keyword search and the available steps |
| Customs documents are missing | The quote is put On Hold with the list of missing documents, and it clears when they are attached |
| Weather service unavailable | Cached port weather and simulated storms are used, and live polling runs in its own thread so it cannot stall the engine |
| A monitoring agent raises an error | It returns a Medium score of 50 with the error message, and the cycle continues |
| LangGraph is not installed | The agents run in a plain sequential loop instead |
| PDF library is not available | The Document agent reports it and the rest of the quote is unaffected |
| Server error | A clean JSON error is returned without a traceback, and the failure is counted in the metrics |
| Runtime reset in Colab | The database and secrets are restored from the Google Drive backup |

### Troubleshooting

| Problem | Fix |
|---|---|
| "NO GPU" appears at the start of the notebook | Runtime, Change runtime type, choose T4 GPU, then restart and run all |
| The app link does not appear or the server did not start | Check the last lines of `/content/server.log`, printed by the start cell, and run the start cell again |
| Models take a long time to download | Add `HF_TOKEN` as a Colab secret. You can sign in while the models load |
| Users or quotes disappeared after a reset | Allow Google Drive access so the database is backed up and restored |
| Email OTP does not arrive | Set `EMAIL_ID` and `EMAIL_PASSWORD` (a Gmail app password), or use the security question |
| Browser warns about a dangerous site | Use the Colab proxy link shown by the last cell, not an unknown tunnel |
| Forecast uses a simple trend | Prophet is optional and not installed, which is expected |
| Docker container does not start | Check that `.env` was created from `app/.env.example`, and use the GPU compose file only with the NVIDIA container runtime |
| Copilot answers "I do not know" | Open Copilot insights, then teach an answer on the Teach Copilot page |


## Access Control

| Role | Accessible pages | Permitted actions |
|---|---|---|
| Admin | All | All, including user management and Copilot teaching |
| Operations Manager | Route, Carriers, Weather, Customs, Approvals, Digital Twin, Reports, Data Feed, Command Center | View, resolve, approve, run agents, upload data, quote |
| Freight Broker | Spot Quotes, Carriers, Margin, Approvals, Digital Twin, Reports, Command Center | View, resolve, quote |
| Auditor | Most pages, including Admin | View only |
| Customer | Spot Quotes, Notifications, Command Center | Request quotes |

All roles also have access to the Copilot and their own profile. Admin cannot be selected during public registration.

### Testing methodology

- **Test set.** A set of questions that were not taught to the Copilot, so the result shows how well it handles new questions. The same questions are used for the baseline and the final run.
- **Reference answers.** Each question has a reference answer written before testing.
- **Scoring.** Each answer is marked Correct, Partially correct, Incorrect or Unanswered. Accuracy is Correct divided by all questions, and response coverage is the share of questions that received an answer. An answer that states something not supported by the data or the sources counts toward the hallucination rate.
- **Latency.** The response time in milliseconds is read from the Copilot response details.
- **Tools.** The Copilot probe and insights pages record how every question was routed, and the knowledge-base evaluator reports recall@1, recall@3 and MRR for each retrieval mode.


## Baseline and Final System

The application started from an existing FreightQuote AI baseline, and the team extended it. Entries marked _to be added_ should be completed by the team from the milestone records.

| Area | Baseline | Added or improved by the team |
|---|---|---|
| Interface and profile | Original interface | Dashboard visuals, profile page features and shared form alignment |
| Copilot teaching | Starter knowledge base | Question and answer pairs collected from team members and taught to the Copilot, then retested |
| Deployment | Colab notebook | Docker deployment with FULL, LITE and OFF modes |
| Model performance | _to be added_ | CPU and GPU optimization and measurement of load time, memory and response speed |
| Documentation | _to be added_ | README, screenshots and final presentation |

---

## Dependencies

<details>
<summary><b>requirements.txt and the purpose of each package</b></summary>

| Package | Purpose |
|---|---|
| fastapi, uvicorn | Web API and application server |
| python-multipart | File uploads |
| pyjwt | Signed login sessions |
| pandas, numpy | Data handling and calculation |
| scikit-learn | RandomForest pricing model |
| vaderSentiment | Sentiment scoring of feedback text |
| pdfplumber | Reading text from uploaded PDFs |
| reportlab | PDF report generation |
| langgraph | Agent pipeline orchestration |
| langdetect | Language detection for questions |
| requests, httpx | Calls to external services such as Slack, Teams and SMS |
| transformers, accelerate | Running Qwen2.5 and NLLB-200 |
| bitsandbytes | Quantization for smaller GPUs |
| sentence-transformers | Embeddings and reranking for search |
| sentencepiece | Tokenizer for NLLB-200 |
| hf_transfer, huggingface_hub | Faster model downloads |
| matplotlib | Charts in reports |
| prophet (optional) | Trend forecasting, with a simpler fallback |

</details>

---

## Deliverables

- Web application with registration, login, five roles and server-side access control
- Six agents and a seven-stage quote pipeline, with approvals, alerts and an audit log
- AI Copilot using database queries, sourced knowledge-base answers and taught answers
- Simulators for route, quote, carrier, weather, customs and margin scenarios
- Command Center with a live fleet map, Data Feed Center, Digital Twin and PDF reports
- FULL, LITE and OFF runtime modes with Docker files for CPU and GPU
- Colab notebook that builds and starts the complete application

---

## Team

**Mentor:** Mohamedsipli M

**Team members:**

1. Anshu Bauskar
2. Aparna Pulimoottil Jaykumar
3. Bhargav Srikar Chegu
4. Bhavana Gudavalli
5. Tirth Tusharkumar Thakkar
6. Venu Kumar P J

---

## Challenges and Future Work

### Challenges

- Keeping the application consistent between Colab and Docker required several dependency and deployment fixes.
- The large models did not fit on every machine, which led to the FULL, LITE and OFF modes with automatic fallback.
- Memory and model compatibility issues appeared on smaller GPUs and CPU-only setups.
- The Copilot initially left many questions unanswered, so the baseline was measured and the answer rate was improved through taught answers and a larger knowledge base.

### Limitations

- Vessel, shipment, carrier and price-training records are simulated. Production use needs live AIS and carrier-rate feeds.
- Weather freshness depends on the availability of Open-Meteo.
- Simulator parameters and Monte Carlo distributions should be calibrated against historical operational records.
- The pricing model trains on generated data until real freight rates are supplied.
- The application uses SQLite, which suits a demonstration and a single server. A multi-user production deployment would need a client-server database.
- Retrieval quality depends on the documents in the knowledge base, and the built-in policy text is illustrative.

### Future work

- Continue expanding the knowledge base and evaluate it on a larger question set.
- Connect live port, carrier and shipment data.
- Improve model speed on CPU and GPU.
- Add further reports and analytics.

---

## Acknowledgements

- **Mentor:** Mohamedsipli M
- **Infosys Springboard** for the internship programme and the project brief.
- **Original baseline:** the FreightQuote AI application provided as the starting point for this project.

---

## License

This project is licensed under the MIT License. The full text is in the `LICENSE` file.
