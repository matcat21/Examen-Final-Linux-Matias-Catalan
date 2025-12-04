Proyecto Final: Automatización de Infraestructura DevSecOps (TechSolutions)

Este repositorio contiene la suite de scripts de Shell Scripting estructurado diseñada para automatizar el aprovisionamiento, endurecimiento (hardening) y la estrategia de respaldo de un servidor Linux destinado a alojar un microservicio web contenerizado. El proyecto sigue los principios de Infraestructura como Código (IaC) para garantizar la reproducibilidad y la seguridad del entorno.

Autor: Matías Alejandro Catalán Martinez

---

## 1. Guía de Despliegue

A continuación, se detalla el procedimiento estricto para desplegar el entorno productivo desde una instalación base de Linux.

# Pre-requisitos
* Sistema Operativo Linux (Ubuntu Server o Xubuntu).
* Acceso con privilegios de `sudo`.

### Pasos de Ejecución Estricta

1.  **Clonar el Repositorio:**
    ```bash
    git clone https://github.com/matcat21/Examen-Final-Linux-Matias-Catalan.git
    ```

2.  **Otorgar Permisos de Ejecución:**
    Se deben dar permisos de ejecución a todos los scripts del proyecto:
    ```bash
    chmod +x deploy/setup.sh security/hardening.sh maintenance/backup.sh
    ```

3.  **Módulo 1: Aprovisionamiento de Infraestructura (`setup.sh`)**
    Este script instala Docker, UFW, crea la estructura de directorios (`/opt/webapp/html`), genera el archivo `index.html`, y despliega el contenedor NGINX en el puerto 8080.
    ```bash
    sudo ./deploy/setup.sh
    ```

4.  **Módulo 2: Endurecimiento del Sistema (`hardening.sh`)**
    Este script configura la política de seguridad, activa UFW (Default Deny), abre los puertos esenciales (22/8080), y deshabilita el login de `root` por SSH.
    ```bash
    sudo ./security/hardening.sh
    ```

5.  **Verificación Funcional:**
    Verificar el acceso al microservicio web: `http://[IP_Servidor]:8080`.

6.  **Módulo 3: Estrategia de Respaldo (`backup.sh`)**
    Este script crea el archivo `.tar.gz` con marca de tiempo y simula la replicación local (`rsync`) y remota (`scp`).
    ```bash
    sudo ./maintenance/backup.sh
    ```

---

## 2. Justificación de Seguridad

El endurecimiento del sistema (Hardening) es la base de la seguridad defensiva y se implementa con dos medidas críticas, esenciales para la confidencialidad, integridad y disponibilidad del servidor.

**Deshabilitar `PermitRootLogin` por SSH:**
Desactivar el acceso directo al usuario `root` por SSH es la principal defensa contra los ataques automatizados de fuerza bruta. El usuario `root` es universalmente conocido y, por lo tanto, el objetivo número uno de cualquier atacante. Forzar a los administradores a iniciar sesión con un usuario estándar `sysadmin` y luego escalar privilegios con `sudo` dificulta el éxito del atacante. Esto reduce drásticamente el riesgo de un compromiso total del sistema a través de credenciales robadas o adivinadas, asegurando la **Disponibilidad** del servicio.

**Filtrado de Puertos con Política "Default Deny":**
Al configurar `ufw default deny incoming`, aplicamos el principio de menor privilegio a nivel de red, lo que se traduce en "Lo que no está explícitamente permitido, está prohibido". Esto minimiza la superficie de ataque del servidor. Solo se abren los puertos esenciales: el 22 para la administración remota segura y el 8080 para el acceso legítimo a la aplicación. Cualquier otro servicio que escuche permanece invisible y bloqueado, previniendo el reconocimiento y la explotación de servicios innecesarios, fortaleciendo la confidencialidad del sistema y evitando el riesgo de ataques DDOS por puertos no securizados.

---

## 3. Registro de Evidencia

Las siguientes capturas certifican la correcta ejecución y aplicación de los requisitos de automatización y seguridad:

| Archivo de Evidencia | Requisito Verificado | Comando de Verificación |
| :--- | :--- | :--- |
| `evidence/ufw_status.png` | UFW con Default Deny y puertos 22/8080 abiertos. | `sudo ufw status verbose` |
| `evidence/web_access.png` | Contenedor desplegado, accesible y contenido web generado. | Navegador: `http://localhost:8080` |
| `evidence/ssh_config.png` | Deshabilitación del acceso directo de root por SSH. | `grep "PermitRootLogin" /etc/ssh/sshd_config` |