#!/usr/bin/env bash
# Script: backup.sh
# Módulo 3:
# Finalidad: Generar un .tar.gz con timestamp y replicarlo local/remotamente.


# Configuración segura
set -euo pipefail

# --- Variables Globales ---
SOURCE_DIR="/opt/webapp/html"
BACKUP_LOCAL_DIR="/var/backups/webapp"
# Marca de tiempo dinámica: YYYY-MM-DD_HHMM
TIMESTAMP=$(date +%Y-%m-%d_%H%M)
BACKUP_FILENAME="backup_web_${TIMESTAMP}.tar.gz"
BACKUP_FULL_PATH="${BACKUP_LOCAL_DIR}/${BACKUP_FILENAME}"


REMOTE_USER="sysadmin"
REMOTE_HOST="192.168.1.10" # IP ficticia o localhost para la prueba

echo "=========================================================="
echo " INICIANDO ESTRATEGIA DE RESPALDO"
echo "=========================================================="

# 1. Crear directorio de seguridad local (Idempotencia)
echo "1/4. Creando directorio de respaldo local: '$BACKUP_LOCAL_DIR'"
mkdir -p "$BACKUP_LOCAL_DIR"

# 2. Empaquetado y Compresión (.tar.gz)
echo "2/4. Generando backup comprimido: '$BACKUP_FILENAME'"
# -c (create), -z (gzip), -f (file)
tar -czf "$BACKUP_FULL_PATH" -C "$(dirname "$SOURCE_DIR")" "$(basename "$SOURCE_DIR")"

if [ $? -ne 0 ]; then
    echo " ERROR: Falló la compresión TAR. Abortando respaldo." >&2
    exit 1
fi

# 3. Sincronización Local (rsync al directorio de seguridad)
echo "3/4. Sincronización local con rsync..."
# rsync: -a (archive mode), -v (verbose)
rsync -av --progress "$BACKUP_FULL_PATH" "$BACKUP_LOCAL_DIR"

# 4. Sincronización Remota (scp con sintaxis correcta)
echo "4/4. Implementando sintaxis de transferencia segura (SCP) a host remoto..."
echo "   - Comando a ejecutar (Simulación): scp \"$BACKUP_FULL_PATH\" \"$REMOTE_USER@$REMOTE_HOST:~/backups/\""


# Para esta prueba, usaremos 'echo' para la sintaxis y luego un 'if' que simula el chequeo:

if scp -o ConnectTimeout=5 -q "$BACKUP_FULL_PATH" "$REMOTE_USER@$REMOTE_HOST:~/backups/" &>/dev/null; then
    echo "   - SCP completado con código de salida 0 (Éxito)."
else

    echo "   - Advertencia: SCP falló (código de salida $?). Asumido fallo de conexión al host ficticio."
fi

echo " Estrategia de respaldo completada."
echo "=========================================================="