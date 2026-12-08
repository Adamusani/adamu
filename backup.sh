#!/usr/bin/env bash
# Nightly backup: database dump + encrypted document store, kept 30 days, copied off-site.
# The documents are already encrypted; the dump is encrypted with GPG before leaving the server.
set -euo pipefail
source /etc/kanoverify.env
STAMP=$(date +%Y%m%d-%H%M)
DEST=/srv/kanoverify/backups
mkdir -p "$DEST"

PGPASSWORD="$KV_DB_PASSWORD" pg_dump -h "$KV_DB_HOST" -U "$KV_DB_USER" -Fc "$KV_DB_NAME" \
  | gpg --batch --yes --encrypt --recipient "${KV_BACKUP_GPG_RECIPIENT:?set KV_BACKUP_GPG_RECIPIENT}" \
  > "$DEST/db-$STAMP.dump.gpg"
tar -C "$KV_PRIVATE_STORAGE_DIR" -czf "$DEST/files-$STAMP.tar.gz" .

find "$DEST" -type f -mtime +30 -delete
# Off-site copy to the secondary site (configure the target with the data centre):
# rsync -a --delete "$DEST/" backup@dr-site:/backups/kanoverify/
echo "Backup $STAMP complete"
