#!/usr/bin/env bash
# Script: setup.sh
# Módulo 1
# Finalidad: Instalar dependencias, crear directorios, descargar docker-compose y configurar usuario.


# Configuración segura: Detiene el script inmediatamente si un comando falla.
set -euo pipefail

# --- Variables Globales ---
INSTALL_DIR="/opt/webapp"
VOLUME_DIR="${INSTALL_DIR}/html"
COMPOSE_URL="https://gist.githubusercontent.com/DarkestAbed/0c1cee748bb9e3b22f89efe1933bf125/raw/5801164c0a6e4df7d8ced00122c76895997127a2/docker-compose.yml"
USER_NAME="sysadmin"
STUDENT_NAME="Matías Catalan Martinez" 

echo "=========================================================="
echo " INICIANDO APROVISIONAMIENTO DEL SERVIDOR"
echo "=========================================================="

# 1. Gestión de Paquetería
echo "1/5. Actualizando índices e instalando herramientas fundamentales..."
# Actualizar índices
#apt update

#apt install -y git curl ufw docker.io docker-compose-plugin

# 2. Estructura de Directorios (Idempotencia)
echo "2/5. Creando estructura de directorios: '$VOLUME_DIR'..."
mkdir -p "$VOLUME_DIR"

# 3. Obtención de Recursos: Descargar docker-compose.yml
echo "3/5. Descargando docker-compose.yml..."
curl -sL "$COMPOSE_URL" -o "${INSTALL_DIR}/docker-compose.yml"

# 4. Generación de Contenido: index.html
echo "4/5. Generando contenido inicial (index.html)..."
cat <<EOF > "${VOLUME_DIR}/index.html"
<!DOCTYPE html>
<html>
<head>
    <title>Servidor Seguro</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f4ff; color: #333; text-align: center; padding-top: 50px; }
        h1 { color: #cc0000; }
        .container { background: white; padding: 20px; border-radius: 8px; box-shadow: 0 4px 8px rgba(0,0,0,0.1); display: inline-block; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Servidor Seguro Propiedad de [${STUDENT_NAME}] - Acceso Restringido</h1>
        <p>El servicio web está en línea y asegurado.</p>
    </div>
</body>
</html>
EOF

# 5. Gestión de Identidad (IAM)
echo "5/5. Creando usuario sysadmin y asignando permisos de Docker..."
if id "$USER_NAME" &>/dev/null; then
    echo "   - Usuario '$USER_NAME' ya existe. Omitiendo creación."
else
    # Crear usuario sin pedir contraseña (-d /home/sysadmin para establecer el home)
    useradd -m -s /bin/bash "$USER_NAME"
    # Establecer una contraseña inicial si es requerido por el entorno (Ejemplo: 'password123')
    # echo "sysadmin:password123" | chpasswd
fi

# Incorporar al grupo docker (si el grupo existe)
if getent group docker; then
    usermod -aG docker "$USER_NAME"
    echo "   - Usuario '$USER_NAME' añadido al grupo 'docker'."
else
    echo "   - Advertencia: El grupo 'docker' no existe. Saltando adición al grupo."
fi

echo " Aprovisionamiento completado."

# 6. Despliegue de la Aplicación (Opcional, pero lógico para una configuración completa)
echo "🚀 Desplegando el contenedor webapp..."
cd "$INSTALL_DIR"

docker compose up -d

echo "Contenedor NGINX iniciado en el puerto 8080."
echo "=========================================================="