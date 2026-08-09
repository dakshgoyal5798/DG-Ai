# DG AI — Intelligent Claim Recovery System

A production-ready full-stack application for distributors to track, manage, and recover pending financial claims using Generative AI and Agentic AI with a strict **human-in-the-loop** approval system.

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────┐
│                    React Frontend                    │
│  Dashboard · Claims Kanban · Approvals · Analytics  │
│         Email AI · Agentic AI · Vector Memory       │
└────────────────────┬────────────────────────────────┘
                     │ REST API (JWT Auth)
┌────────────────────▼────────────────────────────────┐
│               Spring Boot Backend                    │
│  ClaimService · ApprovalService · AgentService      │
│  OpenAiService · GmailService · PineconeService     │
└───┬──────────────┬───────────────┬──────────────────┘
    │              │               │
┌───▼───┐    ┌────▼────┐    ┌─────▼──────┐
│  PG   │    │ OpenAI  │    │  Pinecone  │
│  DB   │    │  GPT-4  │    │  Vectors   │
└───────┘    └────┬────┘    └────────────┘
                  │
            ┌─────▼─────┐
            │  Gmail API │
            └───────────┘
```

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | React 18, React Router, Recharts, react-hot-toast |
| Backend | Java 17, Spring Boot 3.2, Spring Security, JWT |
| Database | PostgreSQL 15 |
| Vector DB | Pinecone (text-embedding-3-small, 1536 dim) |
| AI | OpenAI GPT-4 Turbo (email gen, intent extraction, claim analysis) |
| Email | Gmail API via OAuth2 |
| DevOps | Docker, Docker Compose, Nginx |

---

## Module Summary

| Module | Description |
|--------|-------------|
| **1. Claim Management** | CRUD + Kanban board (New/Follow-up/Resolved/Paid) |
| **2. Dashboard & Analytics** | Stats, aging buckets, bar/pie charts |
| **3. Priority Engine** | Auto-scored: `(amount/10k) + (days×1.5) + (risk×20)` |
| **4. AI Email Engine** | GPT-4 generates follow-up emails by tone |
| **5. Human-in-the-Loop** | Every AI action queued for human Approve/Edit/Reject |
| **6. Gmail Integration** | Read inbox → AI intent extraction → auto-update status |
| **7. Agentic AI** | Daily scheduler scans claims, queues actions autonomously |
| **8. Vector Memory** | Pinecone stores past emails & resolutions for smarter AI |
| **9. Authentication** | JWT-based login/register with user data isolation |

---

## Quick Start

### Prerequisites
- Java 17+
- Node.js 18+
- PostgreSQL 15+
- Docker & Docker Compose (optional but recommended)

---

### Option A: Docker Compose (Recommended)

```bash
# 1. Clone and enter the project
cd dg-ai-system

# 2. Set your API keys
cp .env.example .env
# Edit .env with your OpenAI, Pinecone, Gmail keys

# 3. Start everything
docker-compose up --build

# App running at:
# Frontend → http://localhost:3000
# Backend  → http://localhost:8080
```

---

### Option B: Manual Setup

#### Backend

```bash
cd backend

# 1. Create PostgreSQL database
createdb dgai_db

# 2. Configure application.properties
# Edit src/main/resources/application.properties:
# - spring.datasource.url / username / password
# - openai.api.key
# - pinecone.api.key + pinecone.api.url
# - gmail.client.id / secret / refresh.token / sender.email

# 3. Run
./mvnw spring-boot:run

# Backend starts on http://localhost:8080
```

#### Frontend

```bash
cd frontend

# 1. Install dependencies
npm install

# 2. Start dev server (proxies /api → localhost:8080)
npm start

# Frontend starts on http://localhost:3000
```

#### Load Sample Data

```bash
# After backend starts (schema auto-created), run:
psql -d dgai_db -f init.sql

# Demo login:
# Email: demo@dgai.com
# Password: demo123
```

---

## API Reference

### Authentication
```
POST /api/auth/register    { name, email, password }
POST /api/auth/login       { email, password }
GET  /api/auth/me          (requires Bearer token)
```

### Claims
```
GET    /api/claims                  List all claims (sorted by priority)
GET    /api/claims?status=NEW       Filter by status
GET    /api/claims/:id              Get single claim
POST   /api/claims                  Create claim
PUT    /api/claims/:id              Update claim
PATCH  /api/claims/:id/status       { "status": "FOLLOW_UP" }
DELETE /api/claims/:id              Delete claim
```

### Approvals (Human-in-the-Loop)
```
GET  /api/approvals                 List all approvals
GET  /api/approvals?status=PENDING  Filter pending
POST /api/approvals/generate/:id    Generate AI action for claim
POST /api/approvals/:id/approve     Approve (optionally with edited emailDraft)
POST /api/approvals/:id/reject      Reject action
```

### AI & Analytics
```
GET  /api/dashboard/stats           Full analytics data
POST /api/email/generate/:claimId   { tone, context } → { subject, body }
POST /api/agent/scan                Trigger manual agent scan
GET  /api/agent/logs                Get agent activity log
POST /api/memory/search             { query, topK } → vector results
GET  /api/memory/stats              Pinecone index stats
```

---

## Environment Variables

```properties
# Database
spring.datasource.url=jdbc:postgresql://localhost:5432/dgai_db
spring.datasource.username=postgres
spring.datasource.password=your_password

# JWT
jwt.secret=minimum-256-bit-secret-key
jwt.expiration=86400000

# OpenAI
openai.api.key=sk-proj-...
openai.model=gpt-4-turbo-preview

# Pinecone
pinecone.api.key=pcsk-...
pinecone.api.url=https://your-index.pinecone.io
pinecone.index.name=dg-ai-claims

# Gmail OAuth2
gmail.client.id=...apps.googleusercontent.com
gmail.client.secret=GOCSPX-...
gmail.refresh.token=1//0e...
gmail.sender.email=your@gmail.com

# Agent
agent.followup.trigger.days=30
agent.escalation.trigger.days=60
agent.high.risk.amount.threshold=200000
agent.scan.cron=0 0 9 * * *
```

---

## Gmail OAuth2 Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Create a project → Enable Gmail API
3. Create OAuth2 credentials (Desktop App type)
4. Add your Gmail as a test user
5. Use [OAuth Playground](https://developers.google.com/oauthplayground) to get refresh token:
   - Scope: `https://www.googleapis.com/auth/gmail.modify`
   - Exchange authorization code for tokens
   - Copy the refresh token into your config

---

## Pinecone Setup

1. Create account at [pinecone.io](https://pinecone.io)
2. Create index:
   - Name: `dg-ai-claims`
   - Dimensions: `1536`
   - Metric: `cosine`
3. Copy your API key and host URL into config

---

## Priority Score Formula

```
priority_score = min(100,
  (amount / 10,000)
  + (days_pending × 1.5)
  + (risk_weight × 20)
)

risk_weight:
  HIGH   = 3
  MEDIUM = 2
  LOW    = 1
```

---

## Agentic AI Loop

The agent runs daily at 9:00 AM (configurable via cron):

```
1. Recalculate all priority scores
2. Read unread Gmail inbox → extract intent → update claim statuses
3. Scan all active claims:
   - days_pending >= followup_trigger (30d)    → queue follow-up email
   - days_pending >= escalation_trigger (60d)  → queue escalation email
   - high_risk AND days_pending >= 20          → queue urgent email
4. For each flagged claim:
   - Query Pinecone for past company context
   - Call GPT-4 to suggest action + generate email draft
   - Save to approvals table (status = PENDING)
5. Human reviews approvals → Approve / Edit / Reject
6. On approval: send email via Gmail API + store in Pinecone
```

---

## Project Structure

```
dg-ai-system/
├── backend/
│   ├── src/main/java/com/dgai/
│   │   ├── DgAiApplication.java
│   │   ├── config/        SecurityConfig.java
│   │   ├── controller/    Auth, Claim, Approval, Dashboard, Email, Agent, Memory
│   │   ├── dto/           Request/Response DTOs
│   │   ├── entity/        User, Claim, Approval, EmailLog
│   │   ├── repository/    JPA repositories
│   │   ├── security/      JwtUtils, JwtAuthFilter
│   │   └── service/       Claim, Approval, Agent, OpenAI, Gmail, Pinecone, Dashboard
│   ├── src/main/resources/application.properties
│   ├── Dockerfile
│   └── pom.xml
│
├── frontend/
│   ├── src/
│   │   ├── App.js
│   │   ├── index.css
│   │   ├── context/       AuthContext.js
│   │   ├── services/      api.js
│   │   ├── components/    Layout, AddClaimModal
│   │   └── pages/         Dashboard, Claims, Approvals, Analytics,
│   │                      Agent, EmailAI, Memory, Settings, Login
│   ├── public/index.html
│   ├── Dockerfile
│   ├── nginx.conf
│   └── package.json
│
├── docker-compose.yml
├── init.sql
├── .env.example
└── README.md
```

---

## Security Notes

- All API endpoints require JWT Bearer token (except `/api/auth/**`)
- User data is fully isolated (claims scoped to authenticated user)
- Passwords hashed with BCrypt (strength 10)
- JWT secret should be 256+ bits in production
- API keys stored in environment variables, never in code
- CORS restricted to frontend origin only

---

## License

MIT — Built for DG Distributors claim recovery operations.
