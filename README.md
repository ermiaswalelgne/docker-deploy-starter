# Docker Deploy Starter

A production-ready setup for deploying a backend API with Docker Compose on a cloud VM.

This is the kind of setup I use when clients need a backend API running reliably in production; with a database, reverse proxy, SSL, health checks, and easy updates.

## What's Inside

```
├── backend/          # Spring Boot REST API (Java 17)
├── nginx/            # Reverse proxy config with SSL support
├── docker-compose.yml
├── docker-compose.prod.yml
├── .env.example
└── scripts/          # Deploy & backup helpers
```

## Architecture

```
                    ┌─────────────────────────────────────────┐
                    │              Cloud VM                    │
  Client ──────▶   │  ┌───────┐    ┌─────────┐    ┌────────┐ │
  (HTTPS)          │  │ Nginx │───▶│   API   │───▶│ Postgres│ │
                    │  │ :443  │    │  :8080  │    │  :5432  │ │
                    │  └───────┘    └─────────┘    └────────┘ │
                    │                               ▲         │
                    │                          pgdata volume   │
                    └─────────────────────────────────────────┘
```

## Quick Start (Local Development)

```bash
# 1. Clone and configure
git clone https://github.com/YOUR_USERNAME/docker-deploy-starter.git
cd docker-deploy-starter
cp .env.example .env

# 2. Start everything
docker compose up -d

# 3. Test it
curl http://localhost:8080/api/health
curl http://localhost:8080/api/tasks
```

## Deploy to a Cloud VM

```bash
# 1. SSH into your VM
ssh user@your-server-ip

# 2. Install Docker (Ubuntu)
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER

# 3. Clone and configure
git clone https://github.com/YOUR_USERNAME/docker-deploy-starter.git
cd docker-deploy-starter
cp .env.example .env
nano .env  # Set your production values

# 4. Deploy with production config
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# 5. Verify
docker compose ps
curl http://localhost/api/health
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/health` | Health check |
| GET | `/api/tasks` | List all tasks |
| POST | `/api/tasks` | Create a task |
| GET | `/api/tasks/{id}` | Get a task |
| PUT | `/api/tasks/{id}` | Update a task |
| DELETE | `/api/tasks/{id}` | Delete a task |

## Updating the Application

```bash
# Pull latest changes and rebuild
git pull
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

# Check logs if something goes wrong
docker compose logs -f api
```

## Backup the Database

```bash
# Manual backup
./scripts/backup-db.sh

# Restore from backup
./scripts/restore-db.sh backups/backup-2024-01-15.sql.gz
```

## Configuration

Copy `.env.example` to `.env` and adjust:

| Variable | Description | Default |
|----------|-------------|---------|
| `POSTGRES_DB` | Database name | `appdb` |
| `POSTGRES_USER` | Database user | `appuser` |
| `POSTGRES_PASSWORD` | Database password | (set this!) |
| `API_PORT` | API internal port | `8080` |
| `SPRING_PROFILES_ACTIVE` | Spring profile | `dev` |

## Tech Stack

- **API**: Java 17, Spring Boot 3.2, Spring Data JPA
- **Database**: PostgreSQL 15
- **Proxy**: Nginx (with SSL termination support)
- **Container**: Docker, Docker Compose

## License

MIT
