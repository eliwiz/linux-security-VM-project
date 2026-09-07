#!/bin/bash
# POINTS: 10
#
# checking if auto-updates for unattended-upgrades is enabled, starts disabled
# awards points if already existing package is now enabled

CONFIG_FILE="/etc/apt/apt.conf.d/20auto-upgrades"

# checks for auto updates to be configured with config file existance

if [ ! -f "$CONFIG_FILE" ]; then
	echo "auto-updates not configured yet"
	exit 1
fi

# checking for update-list and unattended-upgrades to be enables

UPDATE_LISTS=$(grep -oP 'APT::Periodic::Update-Package-Lists\s+"\K[01]' "$CONFIG_FILE")
UNATTENDED_UPGRADE=$(grep -oP 'APT::Periodic::Unattended-Upgrade\s+"\K[0-1]' "$CONFIG_FILE")

if [ "$UPDATE_LISTS" == "1" ] && [ "$UNATTENDED_UPGRADE" == "1" ]; then
	echo "auto updates unabled"
	exit 0
else
	echo "auto-update file ests but not fully enabled"
	exit 1
fi
