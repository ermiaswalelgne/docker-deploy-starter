#!/bin/bash
set -euo pipefail

# Simple deploy script - pull latest and restart
# Usage: ./scripts/deploy.sh

echo "==> Pulling latest changes..."
git pull origin main

echo "==> Building and restarting containers..."
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build

echo "==> Waiting for health check..."
sleep 10

if curl -sf http://localhost/api/health > /dev/null 2>&1; then
    echo "==> Deploy successful! API is healthy."
else
    echo "==> WARNING: Health check failed. Check logs:"
    echo "    docker compose logs -f api"
    exit 1
fi

echo "==> Running containers:"
docker compose ps
