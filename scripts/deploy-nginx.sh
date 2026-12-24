#!/bin/bash

set -e

echo "Updating package index..."
apt update

echo "Installing Nginx..."
apt install nginx -y

echo "Validating Nginx configuration..."
nginx -t

echo "Starting Nginx..."
systemctl start nginx

echo "Checking service status..."
systemctl is-active nginx

echo "Checking listening port..."
ss -ltnp 'sport = :80'

echo "Testing HTTP response..."
curl -fI --max-time 10 http://localhost

echo "Nginx deployment completed successfully."
