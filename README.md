# gwd-project

Local development environment for the quiz app. Orchestrates all services via Docker Compose.

## What it does

Runs the scraper, API, and database together locally so you can develop and test without touching production. This repo contains no application code — it just wires the other repos together.

## Repo structure

gwd-project/
  docker-compose.yml    # Orchestrates all local services
  .env                  # Local credentials (gitignored)
  .env.example          # Template for required env vars

## Environment variables

Copy `.env.example` to `.env` and fill in your values before running anything.

| Variable | Description |
| -------- | ----------- |
| `MYSQL_ROOT_PASSWORD` | Root password for the local MySQL instance |
| `MYSQL_DATABASE` | Database name |
| `MYSQL_USER` | MySQL username |
| `MYSQL_PASSWORD` | MySQL password |

The `DB_HOST`, `DB_NAME`, `DB_USER`, and `DB_PASSWORD` vars are derived from these and injected into the scraper and API containers automatically via the `x-db-env` anchor in `docker-compose.yml`.

## Services

| Service | Description | Local URL |
| ------- | ----------- | --------- |
| `db` | MySQL 8.0 database | `127.0.0.1:3307` |
| `scraper` | Puppeteer scraper from `bot-gwd-scraper` | — |
| `api` | PHP Apache API from `api-gwd` | `http://localhost:8080` |

The DB is exposed on port `3307` (not the default `3306`) to avoid conflicts with any local MySQL installation.

## Fresh setup

On first run or after wiping the database volume, you need to run migrations manually to set up the schema:

**1. Start the database:**

```bash
docker compose up -d db
```

**2. Run migrations from `common-gwd`:**

```bash
cd ../common-gwd
npm run migrate:dev
```

**3. Start remaining services:**

```bash
cd ../gwd-project
docker compose up
```

## Common commands

**Start everything:**

```bash
docker compose up
```

**Refresh dev db:**

```bash
# make sure dev db in docker is up and running
# "start db command above"
# make sure proxy is running first
cloud-sql-proxy quizgame-491018:us-west1:quizgame --port=3308 &
npm run db:sync
```

**Start just the database (for running one-time scripts locally):**

```bash
docker compose up -d db
```

**Start the API with live reloading (src files mounted as volume):**

```bash
docker compose up api
```

**Run the scraper once against the local DB:**

```bash
docker compose up --build scraper
```

**Rebuild a specific service after code changes:**

```bash
docker compose up --build <service>
```

**Wipe the database and start fresh:**

```bash
docker compose down -v
```

The `-v` flag removes named volumes including `db-data`, giving you a clean slate. Remember to re-run migrations after doing this.

## Notes

- The API `src/` directory is mounted as a volume so PHP changes reflect immediately without rebuilding
- The scraper runs once and exits — that's expected behavior
- Services wait for the DB healthcheck to pass before starting, so startup order is handled automatically
