#!/bin/bash

# Debt Recovery CRM - Backup Script
# This script creates backups of the database and configuration

set -e

BACKUP_DIR="./backups"
DATE=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="debt_recovery_crm_backup_${DATE}"

echo "🗄️  Starting backup process..."

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Database backup
echo "📊 Backing up database..."
docker-compose -f docker-compose.prod.yml exec -T postgres pg_dump -U postgres debt_recovery_crm > "$BACKUP_DIR/${BACKUP_FILE}.sql"

# Configuration backup
echo "⚙️  Backing up configuration..."
tar -czf "$BACKUP_DIR/${BACKUP_FILE}_config.tar.gz" \
    asterisk/config \
    nginx/nginx.conf \
    nginx/ssl \
    .env 2>/dev/null || true

# Application data backup
echo "💾 Backing up application data..."
docker-compose -f docker-compose.prod.yml exec -T redis redis-cli --rdb /data/dump.rdb
docker cp $(docker-compose -f docker-compose.prod.yml ps -q redis):/data/dump.rdb "$BACKUP_DIR/${BACKUP_FILE}_redis.rdb"

# Create combined backup
echo "📦 Creating combined backup..."
tar -czf "$BACKUP_DIR/${BACKUP_FILE}_complete.tar.gz" \
    "$BACKUP_DIR/${BACKUP_FILE}.sql" \
    "$BACKUP_DIR/${BACKUP_FILE}_config.tar.gz" \
    "$BACKUP_DIR/${BACKUP_FILE}_redis.rdb"

# Cleanup individual files
rm -f "$BACKUP_DIR/${BACKUP_FILE}.sql" \
      "$BACKUP_DIR/${BACKUP_FILE}_config.tar.gz" \
      "$BACKUP_DIR/${BACKUP_FILE}_redis.rdb"

# Remove old backups (keep only last 30 days)
find "$BACKUP_DIR" -name "debt_recovery_crm_backup_*.tar.gz" -mtime +30 -delete

echo "✅ Backup completed: ${BACKUP_FILE}_complete.tar.gz"
echo "📍 Backup location: $BACKUP_DIR/${BACKUP_FILE}_complete.tar.gz"
