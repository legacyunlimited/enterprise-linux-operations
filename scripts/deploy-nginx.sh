#!/bin/bash

set -e

echo "Updating package index..."
apt update

echo "Installing Nginx..."
apt install nginx -y

echo "Downloading website content..."
temp_file=$(mktemp)
trap 'rm -f "$temp_file"' EXIT

curl -fL --max-time 30 \
https://raw.githubusercontent.com/legacyunlimited/enterprise-linux-operations/main/web/index.html \
-o "$temp_file"

echo "Validating downloaded content..."
grep -Fq '<h1>Enterprise Linux Operations</h1>' "$temp_file"

echo "Deploying website with correct permissions..."
install -o root -g root -m 644 \
"$temp_file" /var/www/html/index.html

echo "Validating Nginx configuration..."
nginx -t

echo "Starting Nginx..."
systemctl start nginx

echo "Checking service status..."
systemctl is-active nginx

echo "Checking file permissions..."
ls -l /var/www/html/index.html

echo "Checking listening port..."
ss -ltnp 'sport = :80'

echo "Testing HTTP response..."
curl -fI --max-time 10 http://localhost

echo "Validating website content..."
curl -fsS --max-time 10 http://localhost -o "$temp_file"
grep -F '<h1>Enterprise Linux Operations</h1>' "$temp_file"

echo "Nginx deployment completed successfully."
