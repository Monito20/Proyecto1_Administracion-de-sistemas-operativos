#!/bin/bash
# ========================================================
# AUTO-DEPLOY | THEME: SILVER TECH | PORT: 8029
# ========================================================

# 1. Validación de usuario
if [ -z "$1" ]; then
    echo "ERROR: Debes ingresar el usuario."
    echo "Uso: sudo $0 <nombre_usuario>"
    exit 1
fi

# --- VARIABLES ---
CLIENTE="$1"
PASS_ACCESS=$(openssl rand -base64 12) 
DIR_ROOT="/home/$CLIENTE"
DIR_SITE="$DIR_ROOT/site"
HOST_NAME="${CLIENTE}.local"
PORT_DISPLAY="8029"   # <--- PUERTO 8029
DB_NAME="${CLIENTE}_db"
DB_USER="${CLIENTE}"

echo ">>> INICIANDO SISTEMA SILVER/BLUE PARA: $HOST_NAME..."

# 2. Control de Apache (Evitar conflictos)
if systemctl is-active --quiet apache2; then
    sudo systemctl stop apache2
    sudo systemctl disable apache2
fi

# 3. Usuario Linux
if ! id "$CLIENTE" &>/dev/null; then
    sudo useradd -m -s /bin/bash "$CLIENTE"
    echo "$CLIENTE:$PASS_ACCESS" | sudo chpasswd
fi

# 4. Directorios
sudo mkdir -p "$DIR_SITE"
sudo chown -R "$CLIENTE:$CLIENTE" "$DIR_ROOT"
sudo chmod 755 "$DIR_ROOT"
sudo chmod 755 "$DIR_SITE"

# 5. Base de Datos (CON EL ARREGLO DE CONTRASEÑA)
echo "[*] Configurando Base de Datos..."
sudo mysql -u root <<SQL_CMD
CREATE DATABASE IF NOT EXISTS $DB_NAME;
-- Crea el usuario si no existe
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$PASS_ACCESS';
-- IMPORTANTE: Actualiza la contraseña aunque ya exista (ESTO SOLUCIONA TU ERROR)
ALTER USER '$DB_USER'@'localhost' IDENTIFIED BY '$PASS_ACCESS';
GRANT ALL PRIVILEGES ON $DB_NAME.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
SQL_CMD

# 6. HTML (DISEÑO PLATA / AZUL / GRIS)
echo "[*] Generando Interfaz..."
sudo tee "$DIR_SITE/index.html" > /dev/null <<HTML
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>SERVER: $HOST_NAME</title>
    <style>
        body { 
            background-color: #e8eaf6; /* Gris Plata muy claro */
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            color: #37474f; 
            display: flex; 
            justify-content: center; 
            align-items: center; 
            height: 100vh; 
            margin: 0; 
        }
        .silver-card { 
            background: linear-gradient(to bottom, #ffffff, #f1f3f4);
            width: 650px; 
            border-radius: 8px; 
            box-shadow: 0 10px 25px rgba(0,0,0,0.15); 
            border: 1px solid #cfd8dc;
            overflow: hidden;
        }
        .header { 
            background: linear-gradient(90deg, #1565c0 0%, #42a5f5 100%); /* Azul degradado */
            padding: 25px; 
            text-align: center; 
            color: white; 
            border-bottom: 4px solid #0d47a1;
        }
        h1 { margin: 0; font-size: 22px; text-transform: uppercase; letter-spacing: 1px; }
        .subtitle { font-size: 14px; opacity: 0.9; margin-top: 5px; }
        
        .content { padding: 35px; }
        
        .data-grid { 
            background-color: #eceff1; /* Gris Plata */
            border-radius: 6px; 
            padding: 20px; 
            margin-bottom: 30px;
            border: 1px solid #b0bec5;
        }
        .row { display: flex; justify-content: space-between; margin-bottom: 10px; border-bottom: 1px solid #cfd8dc; padding-bottom: 5px; font-size: 14px; }
        .row:last-child { border: none; margin: 0; padding: 0; }
        .lbl { font-weight: bold; color: #455a64; text-transform: uppercase; font-size: 12px; }
        .val { font-family: monospace; color: #0277bd; font-weight: bold; font-size: 1.1em; }

        .btn-container { display: grid; gap: 20px; }
        
        .link-block { text-align: center; }
        .link-title { 
            display: block; 
            font-size: 12px; 
            font-weight: bold; 
            color: #78909c; 
            margin-bottom: 5px; 
            text-transform: uppercase; 
        }
        
        a.btn { 
            text-decoration: none; 
            display: block; 
            padding: 12px; 
            background: #ffffff;
            color: #1565c0; 
            border: 2px solid #1565c0; 
            border-radius: 5px; 
            font-weight: bold; 
            font-family: monospace;
            transition: 0.3s;
        }
        a.btn:hover { 
            background: #1565c0; 
            color: #ffffff; 
            box-shadow: 0 5px 15px rgba(21, 101, 192, 0.3);
        }

        footer { text-align: center; padding: 15px; font-size: 11px; color: #90a4ae; background: #f9f9f9; border-top: 1px solid #eee; }
    </style>
</head>
<body>
    <div class="silver-card">
        <div class="header">
            <h1>Servidor Activo</h1>
            <div class="subtitle">$HOST_NAME</div>
        </div>
        
        <div class="content">
            <div class="data-grid">
                <div class="row"><span class="lbl">Usuario</span> <span class="val">$CLIENTE</span></div>
                <div class="row"><span class="lbl">Contraseña</span> <span class="val">$PASS_ACCESS</span></div>
                <div class="row"><span class="lbl">Base de Datos</span> <span class="val">$DB_NAME</span></div>
                <div class="row"><span class="lbl">Puerto Web</span> <span class="val">$PORT_DISPLAY</span></div>
            </div>

            <div class="btn-container">
                <div class="link-block">
                    <span class="link-title">1. Ir al Sitio Web</span>
                    <a href="http://$HOST_NAME:$PORT_DISPLAY" target="_blank" class="btn">
                        http://$HOST_NAME:$PORT_DISPLAY
                    </a>
                </div>
                
                <div class="link-block">
                    <span class="link-title">2. Abrir phpMyAdmin</span>
                    <a href="http://$HOST_NAME:$PORT_DISPLAY/phpmyadmin/" target="_blank" class="btn">
                        http://$HOST_NAME:$PORT_DISPLAY/phpmyadmin/
                    </a>
                </div>
            </div>
        </div>
        <footer>System Deployment v5.0 | Silver Edition</footer>
    </div>
</body>
</html>
HTML
sudo chown "$CLIENTE:$CLIENTE" "$DIR_SITE/index.html"

# 7. Configuración Nginx
echo "[*] Configurando Virtual Host..."
CONF_NGINX="/etc/nginx/sites-available/$HOST_NAME"

sudo tee "$CONF_NGINX" > /dev/null <<NGINX
server {
    listen 80;
    server_name $HOST_NAME;
    root $DIR_SITE;
    index index.html index.php;

    location / {
        try_files \$uri \$uri/ =404;
    }

    location ~ \.php$ {
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php8.1-fpm.sock; 
    }
}
NGINX

# 8. Integración phpMyAdmin
if [ -d "/usr/share/phpmyadmin" ]; then
    if [ -L "$DIR_SITE/phpmyadmin" ]; then
        sudo rm "$DIR_SITE/phpmyadmin"
    fi
    sudo ln -s /usr/share/phpmyadmin "$DIR_SITE/phpmyadmin"
    echo "[OK] phpMyAdmin integrado."
else
    echo "[WARN] phpMyAdmin no encontrado."
fi

# 9. Reinicio
sudo ln -s "$CONF_NGINX" /etc/nginx/sites-enabled/ 2>/dev/null
sudo nginx -t && sudo systemctl reload nginx
sudo systemctl restart vsftpd

# 10. Salida
TXT_FILE="$DIR_ROOT/acceso_silver.txt"
echo "URL: http://$HOST_NAME:$PORT_DISPLAY | User: $CLIENTE | Pass: $PASS_ACCESS" | sudo tee "$TXT_FILE" > /dev/null
sudo chmod 600 "$TXT_FILE"
sudo chown "$CLIENTE:$CLIENTE" "$TXT_FILE"

echo ""
echo "=========================================="
echo " INSTALACIÓN PLATA/AZUL COMPLETADA"
echo "=========================================="
echo " Web: http://$HOST_NAME:$PORT_DISPLAY"
echo " PMA: http://$HOST_NAME:$PORT_DISPLAY/phpmyadmin/"
echo "=========================================="
