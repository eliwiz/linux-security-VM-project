#!/bin/bash

# POINTS: -5

# checking if the legit health logger service still exists
# removes points if service was falsefully removed

if systemctl list-unit-files 2>/dev/null | grep -q "log-health-monitor"; then
	echo "log-health-monitor service still exists YAY"
	exit 0
else
	echo "log-health-monitor removed NOOOO"
	exit 1
fi
