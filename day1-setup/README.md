# Day 1 — Self-host n8n and learn its execution model

Goal: n8n running on Docker Compose with Postgres, and one working workflow per trigger type.

## 1. Start the stack (15 minutes)

From the repo root, in PowerShell:

```powershell
docker --version            # check Docker Desktop is running
Copy-Item .env.example .env
.\scripts\generate-secrets.ps1
docker compose up -d
docker compose ps           # both services should be "running" / "healthy"
```

Open http://localhost:5678 and create your owner account. On Mac/Linux use `cp` and `./scripts/generate-secrets.sh`.

Why Postgres and not the default SQLite: client installs need backups, concurrent executions and a database you can inspect. Practise on the setup you will deploy.

## 2. Public HTTPS URL for webhooks (10 minutes)

Meta, Razorpay and other senders cannot reach `localhost`. A free Cloudflare quick tunnel fixes that:

```powershell
winget install --id Cloudflare.cloudflared
cloudflared tunnel --url http://localhost:5678
```

Copy the `https://<random>.trycloudflare.com` URL it prints, set `WEBHOOK_URL=` to it in `.env`, then `docker compose up -d` again. The URL changes each time you start the tunnel; a named tunnel on your own domain keeps it fixed (do that for clients).

## 3. The execution model (45 minutes)

- Nodes pass an **array of items**; most nodes run once per item. Five rows in → the next node runs five times.
- Expressions: `{{ $json.field }}` (current item), `{{ $('Node name').item.json.field }}` (a previous node's matching item), `{{ $input.all() }}` in Code nodes, `{{ $now }}` (Luxon date).
- **Pin data** on a trigger after one real run, so you can rebuild the rest without triggering again.
- Test vs production: **Test workflow** runs in the editor; **Activate** turns on schedules and production webhook URLs.

## 4. Import the three workflows (1–1.5 hours)

Workflows → Create → ⋯ → **Import from File**. Each has a sticky note with setup steps.

| File | Trigger | What it does |
| --- | --- | --- |
| [`day1-schedule-rates-to-sheets.json`](workflows/day1-schedule-rates-to-sheets.json) | Schedule, daily 9 am IST | Fetches USD→INR/EUR/AED (free API, no key), appends a row to Google Sheets |
| [`day1-webhook-echo.json`](workflows/day1-webhook-echo.json) | Webhook (POST) | Replies with what it received, using Respond to Webhook |
| [`day1-form-lead-to-sheets.json`](workflows/day1-form-lead-to-sheets.json) | n8n Form | Enquiry form → cleans name/phone/email → appends to a Leads sheet |

The two Google Sheets workflows use the OAuth2 credential you made on Day 0.

**Break them on purpose** (this is where the learning is):
1. In *Get exchange rates*, change the URL to `https://httpbin.org/status/500`. Watch Retry On Fail try 3 times, then fail. Put it back.
2. Send the echo webhook a body that is not JSON. What does `$json.body` contain?
3. Submit the form with phone `098100-00001`. Check the sheet shows `+919810000001`.

## 5. Credentials rules

- Create a credential once and reuse it across nodes and workflows.
- Never type secrets into Set, Code or HTTP nodes directly; they end up in exported JSON.
- Exported workflows reference credentials by name only. Anyone importing picks their own.

## 6. n8n Academy

Enrol at https://learn.n8n.io/ and finish the first course. It is free and gives a certificate and badge for LinkedIn.

## Done when

- [ ] `docker compose ps` shows both services healthy, and n8n survives `docker compose restart`
- [ ] All three workflows ran successfully at least once (see **Executions**)
- [ ] The three "break it" experiments done
- [ ] First n8n Academy course finished
