#!/bin/bash
# Script to get upgradable package count for host or LXC

ENTITY_TYPE="$1"
LXC_ID="$2"

# Use [[ ... ]] for robust string comparison
if [[ "$ENTITY_TYPE" == "host" ]]; then
    # Check the host directly
    apt list --upgradable 2>/dev/null | grep upgradable | wc -l

# Check if the entity is an LXC container
elif [[ "$ENTITY_TYPE" == "lxc" ]]; then
    # 1. Update package lists inside the container
    sudo pct exec "$LXC_ID" -- apt update > /dev/null 2>&1 || true

    # 2. Extract the number of upgradable packages
    sudo pct exec "$LXC_ID" -- apt list --upgradable 2>/dev/null | grep upgradable | wc -l

else
    # Output 0 if the entity type is unknown (or if the script failed to match)
    echo 0
fi