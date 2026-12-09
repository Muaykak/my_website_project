#!/usr/bin/env sh

set -eu

# This script will create a self-signed
# Inside

EXPOSE_PORT=${MY_NGINX_EXPOSE_PORT}
FRONTEND_PORT=${MY_FRONTEND_EXPOSE_PORT}
BACKEND_PORT=${MY_BACKEND_EXPOSE_PORT}
DOZZLE_PORT=${MY_DOZZLE_EXPOSE_PORT}
REDIS_COMMANDER_EXPOSE_PORT=${MY_REDIS_COMMANDER_EXPOSE_PORT}
NGINX_DOMAIN_NAME=${MY_DOMAIN_NAME}

MY_INIT_FILE="./my_nginx_init"

if [ ! -f "${MY_INIT_FILE}" ]; then

## Check the cert directory

## then generate the key and self-signed certificate using openssl
#openssl req -x509 -noenc -days 365 -newkey rsa:2048 \
#	-keyout "${CERT_DIR}/server.key" \
#	-out "${CERT_DIR}/server.crt" \
#	-subj "/CN=${NGINX_DOMAIN_NAME_TRANSC}"

#chmod 644 "${CERT_DIR}/server.crt"
#chmod 600 "${CERT_DIR}/server.key"


MY_NGINX_CONF_FILE_PATH="/etc/nginx/conf.d/default.conf"

# now modifying the nginx configuration file
sed -i -E -e "s|^([[:space:]]+)ssl_certificate[[:space:]]+.*;$|\1ssl_certificate /nginx/server.crt;|" \
  -e "s|^([[:space:]]+)ssl_certificate_key[[:space:]]+.*;$|\1ssl_certificate_key /nginx/server.key;|" \
  -e "s|^([[:space:]]+)listen[[:space:]]+[0-9]+[[:space:]]ssl;$|\1listen ${MY_NGINX_EXPOSE_PORT} ssl;|" \
  -e "s|^([[:space:]]+)listen[[:space:]]+\[\:\:\]\:[0-9]+[[:space:]]ssl;$|\1listen [::]:${MY_NGINX_EXPOSE_PORT} ssl;|" \
  -e "s|^([[:space:]]+)proxy_pass[[:space:]]+http://frontend:[0-9]+(.*);$|\1proxy_pass http://frontend:${FRONTEND_PORT}\2;|" \
  -e "s|^([[:space:]]+)proxy_pass[[:space:]]+http://backend:[0-9]+(.*);$|\1proxy_pass http://backend:${BACKEND_PORT}\2;|" \
  -e "s|^([[:space:]]+)proxy_pass[[:space:]]+http://dozzle:[0-9]+(.*);$|\1proxy_pass http://dozzle:${DOZZLE_PORT}\2;|" \
  -e "s|^([[:space:]]+)proxy_pass[[:space:]]+http://redis-commander:[0-9]+(.*);$|\1proxy_pass http://redis-commander:${REDIS_COMMANDER_EXPOSE_PORT}\2;|" \
  -e "s|^([[:space:]]+)server_name[[:space:]]+.*;$|\1server_name ${NGINX_DOMAIN_NAME} ${MY_LOCAL_IP_ADDRESS}.sslip.io;|" \
  "${MY_NGINX_CONF_FILE_PATH}"

touch "${MY_INIT_FILE}"

fi


