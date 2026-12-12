# n8n Automation Portfolio

Production-style workflow automation with self-hosted [n8n](https://n8n.io): signed webhooks, error handling, AI agents with RAG, n8n as an MCP server, and **LeadPilot**, a WhatsApp/email lead follow-up agent for small businesses.

Built by [Joydeep Das](https://linkedin.com/in/joydeep1611) as an 8-day learning sprint.

| Day | Topic | Folder | Status |
| --- | --- | --- | --- |
| 0 | Foundations: REST APIs, JSON, OAuth 2.0, Docker | [`day0-foundations`](day0-foundations) | Ready |
| 1 | Self-hosting n8n with Docker + Postgres, triggers, credentials | [`day1-setup`](day1-setup) | Ready |
| 2 | Flow control, sub-workflows, error handling | `day2-error-handling` | Planned |
| 3 | Secure webhooks: HMAC, idempotency, retries, rate limits | `day3-webhooks` | Planned |
| 4 | AI agent with Claude/OpenAI, RAG and tools | `day4-ai-agent` | Planned |
| 5 | n8n as an MCP server | `day5-mcp` | Planned |
| 6–7 | LeadPilot portfolio project + case study | `leadpilot` | Planned |

## Run it

```bash
cp .env.example .env
./scripts/generate-secrets.sh   # fills POSTGRES_PASSWORD and N8N_ENCRYPTION_KEY
docker compose up -d
# open http://localhost:5678
```

Back up `.env`. If `N8N_ENCRYPTION_KEY` is lost, every saved credential has to be entered again.

## Importing a workflow

In n8n: **Workflows → Create → ⋯ menu → Import from File**, choose a `.json` from a day's `workflows/` folder, then open each node that shows a warning and pick your own credential.

Exported workflows in this repo never contain credentials or API keys.
