# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Idioma

Todos los mensajes de commit git deben escribirse en **español**.

## Development environment

All development runs through Docker Compose. There is no local Ruby installation assumed.

```bash
# Start / stop
docker compose up -d
docker compose down

# Rails console
docker compose exec app rails console

# Run a migration
docker compose exec app rails db:migrate

# Run all tests
docker compose exec app rails test

# Run a single test file
docker compose exec app rails test test/models/user_test.rb

# Run a single test by line number
docker compose exec app rails test test/models/user_test.rb:12

# Lint
docker compose exec app bin/rubocop

# Full CI suite (lint + security + tests)
docker compose exec app bin/ci
```

**Port mapping** — local ports 3000, 5432–5434 were already occupied at setup time:
- App → `http://localhost:3001`
- PostgreSQL → `localhost:5435`

**After running any `rails generate ...` inside the container**, files are created as root. Fix ownership before editing from the host:
```bash
docker run --rm -v $(pwd):/rails busybox chown -R 1000:1000 /rails
```

## Architecture

### Authentication (Rails 8 built-in)

Authentication is implemented with `rails generate authentication` — no Devise or other gem.

- `app/controllers/concerns/authentication.rb` — the core concern. Included in `ApplicationController`, adds `before_action :require_authentication` globally.
- Use `allow_unauthenticated_access` in a controller to opt out (e.g., `SessionsController`, `RegistrationsController`, `PasswordsController`).
- `Current.session` and `Current.user` are set per-request via `ActiveSupport::CurrentAttributes` (`app/models/current.rb`).
- Sessions are stored in the `sessions` table (not the cookie store). The cookie holds only a signed `session_id`.

**Routes:**
```
POST   /session          → login
DELETE /session          → logout
POST   /registration     → signup
POST/PATCH /passwords    → forgot/reset password (token-based, email delivery)
GET    /                 → home#index (requires auth, redirects to /session/new)
```

### Database — Solid Stack

Rails 8's three database-backed adapters are configured but all point to the same PostgreSQL instance in production (separate logical databases for primary, cache, queue, cable). Schemas live in `db/cache_schema.rb`, `db/queue_schema.rb`, `db/cable_schema.rb`. Solid Queue can optionally run inside Puma via `SOLID_QUEUE_IN_PUMA=1`.

### Assets

Propshaft (asset pipeline) + Tailwind CSS v4 via `tailwindcss-rails` (standalone binary, no Node required). In development, `Procfile.dev` runs the Rails server and the Tailwind watcher together via `foreman`. The Tailwind source is in `app/assets/tailwind/application.css`.

### Testing

Tests use Minitest. `SessionTestHelper` (auto-included in integration tests) provides `sign_in_as(user)` and `sign_out`. Fixtures cover users. Parallel test execution is enabled by default.

### Docker files

| File | Purpose |
|------|---------|
| `Dockerfile.dev` | Development image — full deps, foreman, volume-mounted source |
| `Dockerfile` | Production multi-stage — slim runtime, non-root `rails` user, Thruster wraps Puma |
| `docker-compose.yml` | Dev: app + postgres |
| `docker-compose.prod.yml` | Prod: app + postgres + nginx |
| `entrypoints/docker-entrypoint.dev.sh` | Runs `db:prepare` then starts app |
| `entrypoints/docker-entrypoint.prod.sh` | Runs `db:migrate` then starts app |

Production uses Thruster (`bin/thrust`) in front of Puma for HTTP/2, gzip/brotli, and asset caching. Nginx sits in front of that as the edge reverse proxy.

## Environment variables

Copy `.env.example` to `.env` (gitignored). Required vars:

| Variable | Description |
|----------|-------------|
| `RAILS_MASTER_KEY` | Contents of `config/master.key` |
| `POSTGRES_USER` / `POSTGRES_PASSWORD` / `POSTGRES_DB` | DB credentials |
| `DATABASE_URL` | Set automatically by docker-compose; override for prod |
