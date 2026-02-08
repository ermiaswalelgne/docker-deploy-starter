#!/bin/bash
set -euo pipefail

# Restore PostgreSQL database from backup
# Usage: ./scripts/restore-db.sh backups/backup-2024-01-15.sql.gz

if [ -z "${1:-}" ]; then
    echo "Usage: $0 <backup-file.sql.gz>"
    echo "Available backups:"
    ls -la backups/backup-*.sql.gz 2>/dev/null || echo "  No backups found"
    exit 1
fi

BACKUP_FILE="$1"

if [ ! -f "$BACKUP_FILE" ]; then
    echo "Error: Backup file not found: $BACKUP_FILE"
    exit 1
fi

echo "==> WARNING: This will overwrite the current database!"
read -p "Continue? (y/N) " -n 1 -r
echo

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "==> Restoring from: $BACKUP_FILE"
    gunzip -c "$BACKUP_FILE" | docker compose exec -T postgres psql -U "${POSTGRES_USER:-appuser}" -d "${POSTGRES_DB:-appdb}"
    echo "==> Restore complete."
else
    echo "==> Cancelled."
fi
