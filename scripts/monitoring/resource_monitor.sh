#!/bin/bash

# Resource Monitor Script
# Author: Glory Kanda
# Description: Monitors CPU, Memory, and Disk usage with alerts

# Configuration

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
CHECK_INTERVAL=2

# Color codes for output

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' 

send_alert() {

    local resource="$1"
    local usage="$2"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    echo -e "$RED [$timestamp] ALERT: $resource usage exceeded threshold! Current: ${usage}%${NC}"

    echo "[$timestamp] ALERT: $resource usage at ${usage}%" >> /tmp/resource_alerts.log
}

# Function to check if value exceeds threshold

check_threshold() {
    local value=$1
    local threshold=$2
    local resource=$3

    if ((value >= threshold)); then
        send_alert "$resource" "$value"
        return 1
    
    elif ((value >= threshold - 10)); then
        echo -e "${YELLOW} [WARNING] $resource usage is getting high: ${value}%${NC}"
        return 2
    else 
        return 0
    fi 
}

display_header() {

    clear
    echo "====================================================="
    echo "           SYSTEM RESOURCE MONITOR"
    echo "====================================================="
    echo "Thresholds: CPU: ${CPU_THRESHOLD}% | Memory: ${MEMORY_THRESHOLD}% | Disk: ${DISK_THRESHOLD}%"
    echo "Check Interval: ${CHECK_INTERVAL} seconds"
    echo "====================================================="
    echo ""
}

# Main monitoring loop

while true; do
    display_header

    # Get CPU usage
    cpu_usage=$(top -l 1 | grep "CPU usage" | awk '{print $3 + $5}' | sed 's/%//')
    cpu_usage=${cpu_usage%.*}
    
    # Get Memory usage
    memory_usage=$(top -l 1 | grep "PhysMem" | awk '{print $2 + $6}' | sed 's/[^0-9]*//g')

    # Get Disk usage

    disk_usage=$(top -h / | tail -1 | awk '{print $5}' | sed 's/%//')


    # Display CPU usage with color

    echo -n "CPU Usage: "

    if ((cpu_usage >= CPU_THRESHOLD)); then

        echo -e "${RED}${cpu_usage}"
        send_alert "CPU" "$cpu_usage"
    
    elif ((cpu_usage >= CPU_THRESHOLD - 10)); then
        echo -e "${YELLOW}${cpu_usage}%${NC}"
    
    else
        echo -e "${GREEN}${cpu_usage}%${NC}"

    fi

    # Display Memory usage with color

    echo -n "Memory Usage: "

    if ((memory_usage >= MEMORY_THRESHOLD)); then
        echo -e "${RED}${memory_usage}%${NC}"
        send_alert "Memory" "$memory_usage"
    
    elif ((memory_usage >= MEMORY_THRESHOLD - 10)); then
        echo -e "${YELLOW}${memory_usage}%${NC}"
    
    else
        echo -e "${GREEN}${memory_usage}%${NC}"
    
    fi

    # Display Disk usage with color
    echo -n "Disk Usage: "
    
    if ((disk_usage >= DISK_THRESHOLD)); then

        echo -e "${RED}${disk_usage}%${NC}"
        send_alert "DISK" "$disk_usage"
    
    elif ((disk_usage >= DISK_THRESHOLD - 10)); then

        echo -e "${YELLOW}${disk_usage}%${NC}"
    
    else

        echo -e "${GREEN}${disk_usage}%${NC}"

    fi


    echo ""
    echo "======================================="
    echo "Last check: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "Press Ctrl+C to exit"
    echo "======================================="

    sleep $CHECK_INTERVAL
done