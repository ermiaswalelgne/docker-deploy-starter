#!/bin/bash
set -euo pipefail

# Backup PostgreSQL database from Docker container
# Usage: ./scripts/backup-db.sh

BACKUP_DIR="./backups"
TIMESTAMP=$(date +%Y-%m-%d_%H%M%S)
BACKUP_FILE="${BACKUP_DIR}/backup-${TIMESTAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "==> Creating database backup..."
docker compose exec -T postgres pg_dumpall -U "${POSTGRES_USER:-appuser}" | gzip > "$BACKUP_FILE"

echo "==> Backup saved to: $BACKUP_FILE"
echo "    Size: $(du -h "$BACKUP_FILE" | cut -f1)"

# Keep only last 7 backups
echo "==> Cleaning old backups (keeping last 7)..."
ls -t "$BACKUP_DIR"/backup-*.sql.gz 2>/dev/null | tail -n +8 | xargs -r rm
echo "==> Done."
