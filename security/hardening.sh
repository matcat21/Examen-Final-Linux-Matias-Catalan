#!/usr/bin/env bash
# Script: hardening.sh
# Módulo 2:
# Finalidad: Configurar UFW (firewall) y securizar el demonio SSH.


# Configuración segura
set -euo pipefail

echo "=========================================================="
echo " INICIANDO ENDURECIMIENTO (HARDENING) DEL SISTEMA"
echo "=========================================================="

# --- 1. Seguridad de Red (Firewalling con UFW) ---
echo "1/3. Configurando UFW (Uncomplicated Firewall)..."

# Configuración por defecto: Denegar Todo el Tráfico Entrante
ufw default deny incoming
ufw default allow outgoing
echo "   - Política por defecto establecida: DENY INCOMING, ALLOW OUTGOING."

# Abrir excepciones necesarias
# Puerto 22 (SSH)
ufw allow 22/tcp comment 'SSH Administration'
echo "   - Permiso concedido: Puerto 22 (SSH)."

# Puerto 8080 (Aplicación Web)
ufw allow 8080/tcp comment 'Web App Access'
echo "   - Permiso concedido: Puerto 8080 (Web App)."

# Habilitar UFW (solo si no está activo)
if ! ufw status | grep -q "active"; then
    echo "   - Habilitando firewall UFW."
    ufw --force enable
else
    echo "   - UFW ya estaba activo. Omitiendo habilitación forzada."
fi

# --- 2. Seguridad del Demonio SSH ---
echo "2/3. Securizando la configuración de SSH (/etc/ssh/sshd_config)..."

SSHD_CONFIG_FILE="/etc/ssh/sshd_config"


sed -i '/PermitRootLogin/d' "$SSHD_CONFIG_FILE"


echo "PermitRootLogin no" | sudo tee -a "$SSHD_CONFIG_FILE" > /dev/null
echo "   - 'PermitRootLogin no' configurado."

# Reiniciar el servicio SSH para aplicar los cambios
systemctl restart ssh

# --- 3. Permisos de Sistema de Archivos (Principio de Menor Privilegio) ---

echo "3/3. Aplicando menor privilegio a los scripts de infraestructura..."
chmod 700 setup.sh hardening.sh backup.sh 
chmod 600 /opt/webapp/docker-compose.yml            

echo "✅ Hardening de sistema completado."
echo "=========================================================="