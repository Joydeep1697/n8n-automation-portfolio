# Day 0 — Foundations: REST APIs, JSON, OAuth 2.0, Docker

About 4 hours. Do each exercise by hand before opening n8n: every n8n node is one of these four ideas with a UI on top.

## 1. REST APIs (1 hour)

**Know cold:** methods (GET read, POST create, PUT replace, PATCH update, DELETE remove), status codes (2xx ok, 400 bad input, 401 not logged in, 403 not allowed, 404 not found, 429 slow down, 5xx server broke), headers vs query string vs body, and pagination (page/limit, offset, cursor).

**Exercise:** run every request in [`api-exercises.http`](api-exercises.http) (VS Code "REST Client" extension) or import [`postman_collection.json`](postman_collection.json) into Postman. Free API, no key: `https://jsonplaceholder.typicode.com`.

For each response, write down: the status code, one header, and whether the data came back as an object or an array.

**How it maps to n8n:** the HTTP Request node has the same method / URL / headers / query / body fields, a **Pagination** option, and **Import cURL** — paste any `curl` command and it fills the node.

## 2. JSON (45 minutes)

**Know cold:** object `{}` vs array `[]`, the six types (string, number, boolean, null, object, array), a missing key vs a key set to `null`, and paths like `order.items[0].sku`.

**Exercise:** open [`json-paths.md`](json-paths.md) and write the path for each of the 8 questions before expanding the answers.

**How it maps to n8n:** every item in n8n is `{ "json": {...}, "binary": {...} }`. The expression `{{ $json.customer.phones[0] }}` is exactly a JSON path.

## 3. Auth and OAuth 2.0 (1 hour)

**Know cold:**

| Method | What you send | n8n credential type |
| --- | --- | --- |
| API key | A header such as `x-api-key: ...` or `Authorization: Bearer ...` | Header Auth |
| Basic | `Authorization: Basic base64(user:password)` | Basic Auth |
| Bearer token | `Authorization: Bearer <token>` | Header Auth or Bearer Auth |
| OAuth 2.0 | User approves access in a browser; the app gets an access token (short-lived) + refresh token (long-lived) | OAuth2 credentials (e.g. Google Sheets OAuth2) |

OAuth 2.0 authorization-code flow, in order:
1. App sends the user to the provider with `client_id`, `redirect_uri` and `scope`.
2. User signs in and approves.
3. Provider redirects back to `redirect_uri` with a one-time `code`.
4. App swaps `code` + `client_secret` for an access token and a refresh token.
5. App calls the API with the access token; when it expires, it uses the refresh token to get a new one.

**Exercise:** connect Google Sheets to n8n with OAuth2 (this is also Day 1's credential).
1. [Google Cloud Console](https://console.cloud.google.com/) → create a project → **APIs & Services → Library** → enable *Google Sheets API* and *Google Drive API*.
2. **OAuth consent screen** → External → add your own Gmail as a test user.
3. **Credentials → Create credentials → OAuth client ID** → Web application.
4. In n8n, create a *Google Sheets OAuth2 API* credential and copy the **OAuth Redirect URL** it shows (`http://localhost:5678/rest/oauth2-credential/callback`).
5. Paste that exact URL into the Google client's **Authorized redirect URIs**, save, then copy the Client ID and Secret back into n8n and click **Sign in with Google**.

A `redirect_uri_mismatch` error means step 5's URL is not character-for-character identical.

Read: [OAuth 2 Simplified](https://aaronparecki.com/oauth-2-simplified/).

## 4. Docker (1 hour)

**Know cold:** image (the template) vs container (a running copy), `-p host:container` ports, volumes (data that survives the container), environment variables, and Compose networking (containers reach each other by service name, e.g. `postgres`).

**Exercise:** run [`docker-volume-exercise.ps1`](docker-volume-exercise.ps1) on Windows (or the `.sh` on Mac/Linux). It proves that data survives a container being deleted only when a volume is mounted.

Commands you will use every week:

```bash
docker compose up -d          # start in background
docker compose ps             # what's running
docker compose logs -f n8n    # follow n8n's logs
docker compose pull && docker compose up -d   # upgrade
docker compose down           # stop (volumes kept)
```

Read: [Docker Get Started](https://docs.docker.com/get-started/).

## Done when

- [ ] All requests in the collection run and you can explain each status code
- [ ] All 8 JSON paths answered without peeking
- [ ] Google Sheets OAuth2 credential shows "Account connected" in n8n
- [ ] The volume exercise printed `Survived` for the volume case and `Gone` for the no-volume case
