#!/bin/bash

echo "================================"
echo "INFRASTRUCTURE HEALTH REPORT"
echo "================================"

echo "Timestamp:"
date -u

echo "Hostname:"
hostname

echo "System uptime and load:"
uptime

echo "CPU count:"
nproc

echo "CPU statistics:"
vmstat 1 3

echo "Memory utilization:"
free -h

echo "Root filesystem utilization:"
df -h /

echo "Root filesystem inode utilization:"
df -i /

echo "Network interfaces:"
ip -br addr

echo "Nginx service status:"
systemctl is-active nginx

echo "HTTP availability:"
curl -I --max-time 5 http://localhost

echo "================================"
echo "Health report completed."
echo "================================"
