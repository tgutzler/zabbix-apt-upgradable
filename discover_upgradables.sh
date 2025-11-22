#!/bin/bash
# Zabbix Low-Level Discovery script for PVE Host and LXC Upgradable Packages

# Start JSON array for LLD
echo -n '{"data":['

# --- 1. Discover PVE Host ---
PVE_HOST=$(hostname)
echo -n "{\"{#ENTITY_TYPE}\":\"host\",\"{#ENTITY_ID}\":\"${PVE_HOST}\",\"{#LXC_ID}\":\"0\"},"

# --- 2. Discover LXC Containers ---
# Loop through running container IDs
COUNT=0
for id in $(sudo pct list | grep running | awk 'NR>1 {print $1}'); do

    # *** MODIFIED LINE: Use sudo cat to read the config file ***
    hostname_lxc=$(sudo cat /etc/pve/lxc/${id}.conf | awk -F': ' '/^hostname:/ {print $2}')

    if [ "$COUNT" -gt 0 ]; then
        echo -n ','
    fi

    # Add LXC entity to JSON
    echo -n "{\"{#ENTITY_TYPE}\":\"lxc\",\"{#ENTITY_ID}\":\"${hostname_lxc}\",\"{#LXC_ID}\":\"${id}\"}"
    COUNT=$((COUNT + 1))
done

# Close JSON array
echo ']}'