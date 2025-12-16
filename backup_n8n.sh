#!/bin/bash
set -e

# Cargar variables
source /opt/n8n-backups/.env

DATE=$(date +"%Y-%m-%d_%H-%M")
BACKUP_DIR="/opt/n8n-backups/workflows"

cd /opt/n8n-backups

# Clonar repo si no existe
if [ ! -d ".git" ]; then
  git clone https://${GITHUB_USER}:${GITHUB_TOKEN}@github.com/${GITHUB_USER}/${GITHUB_REPO}.git .
fi

# Limpiar backups antiguos locales
rm -rf ${BACKUP_DIR:?}/*
mkdir -p "$BACKUP_DIR"

echo "➡️ Exportando workflows de n8n..."

# Limpiar tmp en contenedor
docker exec n8n-n8n-1 rm -rf /tmp/n8n_export

# Exportar workflows (ZIP)
docker exec n8n-n8n-1 n8n export:workflow --all --output=/tmp/n8n_export

# Crear dir local
rm -rf "$BACKUP_DIR"
mkdir -p "$BACKUP_DIR"

# Copiar export desde contenedor
docker cp n8n-n8n-1:/tmp/n8n_export "$BACKUP_DIR"

# Si es ZIP, descomprimir
if file "$BACKUP_DIR/n8n_export" | grep -q "Zip archive"; then
  unzip "$BACKUP_DIR/n8n_export" -d "$BACKUP_DIR"
  rm -f "$BACKUP_DIR/n8n_export"
fi

