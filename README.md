# SimpleBank

A simple backend banking application built with Go and PostgreSQL, using [sqlc](https://sqlc.dev/) for type-safe SQL query generation and [golang-migrate](https://github.com/golang-migrate/migrate) for database migrations.

## Features

- **Account management** — create and manage bank accounts with multi-currency support
- **Transaction entries** — record all money movements in and out of accounts
- **Money transfers** — atomic transfers between accounts using database transactions
- **Deadlock prevention** — transfers always lock accounts in a consistent order (by ID) to avoid deadlocks
- **Test coverage** — unit tests for all DB queries and the transfer transaction

## Tech Stack

| Layer | Technology |
|---|---|
| Language | Go 1.26 |
| Database | PostgreSQL |
| SQL codegen | sqlc |
| DB migrations | golang-migrate |
| Driver | lib/pq |
| Testing | testify |

## Project Structure

```
simplebank/
├── db/
│   ├── migration/          # SQL migration files (up/down)
│   ├── query/              # Raw SQL queries (input for sqlc)
│   └── sqlc/               # Auto-generated Go code from sqlc
│       ├── models.go       # DB model structs
│       ├── store.go        # Store + TransferTx transaction
│       └── *.sql.go        # Generated CRUD methods
├── util/
│   └── random.go           # Test helpers (random data generators)
├── Makefile
├── sqlc.yaml
└── go.mod
```

## Database Schema

```
accounts      — id, owner, balance, currency, created_at
entries       — id, account_id, amount, created_at
transfers     — id, from_account_id, to_account_id, amount, created_at
```

## Getting Started

### Prerequisites

- [Go](https://go.dev/) 1.21+
- [Docker](https://www.docker.com/)
- [golang-migrate](https://github.com/golang-migrate/migrate/tree/master/cmd/migrate)
- [sqlc](https://sqlc.dev/)

### Setup

**1. Start PostgreSQL with Docker**

```bash
docker run --name postgres-local -p 5433:5432 \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=postgres \
  -d postgres:latest
```

**2. Create the database**

```bash
make createdb
```

**3. Run migrations**

```bash
make migrateup
```

**4. Run tests**

```bash
make test
```

## Makefile Commands

| Command | Description |
|---|---|
| `make createdb` | Create the `simple_bank` database in Docker |
| `make dropdb` | Drop the database |
| `make migrateup` | Apply all up migrations |
| `make migratedown` | Roll back all migrations |
| `make sqlc` | Regenerate Go code from SQL queries |
| `make test` | Run all tests with coverage |

## Key Design: Transfer Transaction

The `TransferTx` function in `store.go` performs a full money transfer atomically:

1. Creates a `transfers` record
2. Creates debit `entry` for the sender
3. Creates credit `entry` for the receiver
4. Updates both account balances

To prevent deadlocks under concurrent load, accounts are always locked in **ascending ID order**.
