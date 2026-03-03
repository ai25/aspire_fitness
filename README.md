# Aspire Fitness Schema Test Guide

This repository contains a PostgreSQL schema (`ddl.sql`) and SQL tests for expected success/failure cases.

## Contents
- `ddl.sql`: canonical schema (tables, constraints, indexes, triggers, functions)
- `tests/sql/ok`: SQL files that must succeed
- `tests/sql/fail`: SQL files that must fail
- `scripts/test_ddl_with_compose.sh`: starts Postgres, resets schema, applies `ddl.sql`
- `scripts/run_schema_tests.sh`: runs all `ok` and `fail` tests

## Prerequisites
- Docker Desktop (or Docker Engine) with Docker Compose v2
- A shell:
  - Linux/macOS: `bash`
  - Windows: WSL2 (Ubuntu or similar) with `bash`

Default DB settings come from `docker-compose.yml`:
- user: `postgres`
- password: `postgres`
- database: `aspire_fitness_test`
- host port: `5433`

## Run Tests (Linux/macOS/WSL)
From repo root:

```bash
scripts/run_schema_tests.sh
```

Expected ending:

```text
All schema tests passed.
```

## Useful Commands
- Start DB only:
  - `docker compose up -d postgres`
- Rebuild schema only:
  - `scripts/test_ddl_with_compose.sh`
- Stop containers:
  - `docker compose down`

## Troubleshooting
- Docker permission/daemon error: start Docker Desktop and retry.
- Port `5433` already in use: set `POSTGRES_PORT` before running commands.
  - Bash: `export POSTGRES_PORT=5543`
