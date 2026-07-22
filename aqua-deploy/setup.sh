#!/bin/bash
set -e

IMAGE="ricardocia/aquacentinel:latest"
CONTAINER_TMP="temp_aqua_setup"

echo "== Descargando imagen =="
docker pull "$IMAGE"

echo "== Extrayendo docker-compose.yml, nginx/ y .env.example =="
docker create --name "$CONTAINER_TMP" "$IMAGE"
docker cp "$CONTAINER_TMP":/app/docker-compose.yml ./docker-compose.yml
docker cp "$CONTAINER_TMP":/app/nginx ./nginx
docker cp "$CONTAINER_TMP":/app/.env.example ./.env
docker rm "$CONTAINER_TMP"

echo "== Ajustando docker-compose.yml (build -> image) =="
sed -i "s|build: \.|image: $IMAGE|g" docker-compose.yml

echo "== Detectando IP local =="
MY_IP=$(hostname -I | awk '{print $1}')
echo "IP detectada: $MY_IP"

echo "== Ajustando ALLOWED_HOSTS y CSRF_TRUSTED_ORIGINS en .env =="
sed -i "s|^ALLOWED_HOSTS=.*|ALLOWED_HOSTS=localhost,127.0.0.1,$MY_IP|" .env
sed -i "s|^CSRF_TRUSTED_ORIGINS=.*|CSRF_TRUSTED_ORIGINS=http://localhost:8000,http://$MY_IP:8000|" .env

echo ""
echo "Listo. Revisa .env antes de continuar (contraseñas, etc.):"
echo "  nano .env"
echo ""
echo "Luego corre:"
echo "  docker compose up --scale web=3"