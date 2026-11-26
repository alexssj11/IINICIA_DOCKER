#!/bin/bash
set -e

echo "Esperando a PostgreSQL..."
until php -r "exit(@pg_connect('host=postgres dbname=moodle user=moodleuser password=moodlepassword123') ? 0 : 1);"; do
  sleep 2
done

if [ ! -f /var/www/html/config.php ]; then
  echo "Instalando tablas de Moodle 4.5 en PostgreSQL..."
  php /var/www/html/admin/cli/install.php \
    --non-interactive \
    --agree-license \
    --lang=es \
    --wwwroot=http://localhost:8080 \
    --dataroot=/var/www/moodledata \
    --dbtype=pgsql \
    --dbhost=postgres \
    --dbname=moodle \
    --dbuser=moodleuser \
    --dbpass=moodlepassword123 \
    --dbport=5432 \
    --fullname="Plataforma Digital Universitaria IINICIA" \
    --shortname="IINICIA" \
    --adminuser=admin \
    --adminpass=AdminPassword123! \
    --adminemail=admin@iinicia.org

  sed -i "/require_once/i if (!empty(\$_SERVER['HTTP_X_FORWARDED_HOST'])) { \$CFG->wwwroot = (\$_SERVER['HTTP_X_FORWARDED_PROTO'] ?? 'https') . '://' . \$_SERVER['HTTP_X_FORWARDED_HOST']; \$CFG->sslproxy = true; }" /var/www/html/config.php
  chown -R www-data:www-data /var/www/html /var/www/moodledata
  echo "Moodle instalado correctamente!"
fi

exec apache2-foreground