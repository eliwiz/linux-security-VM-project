#!/bin/bash
# POINTS: -5

# makes sure that unattended_upgrades package does not get unintalled for some reason
# removes points if it does

if ! dpkg -l | grep -qw unattended-upgrades; then
	echo "package is missing entirely"
	exit 1
else
	echo "package still exists"
	exit 0
fi
