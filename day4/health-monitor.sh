#!/bin/bash

set -u

echo "================================="
echo "     LINUX HEALTH MONITOR"
echo "================================="
echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "User: $(whoami)"
echo

echo "1. SYSTEM UPTIME"
uptime
echo

echo "2. CPU LOAD AVERAGE"
awk '{print "1 min:", $1, "5 min:", $2, "15 min:", $3}' /proc/loadavg
echo

echo "3. MEMORY USAGE"
free -h
echo

echo "4. DISK USAGE"
df -h /
echo

echo "5. NETWORK CONNECTIVITY"
if curl -fsS --max-time 5 https://example.com -o /dev/null; then
    echo "Network: HTTP OK"
else
    echo "WARNING: HTTP connectivity check failed"
fi

echo
echo "6. DISK ALERT"
disk_usage=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

if (( disk_usage >= 80 )); then
    echo "WARNING: Disk usage is ${disk_usage}%"
else
    echo "Disk usage normal: ${disk_usage}%"
fi

echo
echo "================================="
echo "Health check completed"
echo "================================="
