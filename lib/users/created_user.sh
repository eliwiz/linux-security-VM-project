#!/bin/bash
# POINTS: 5

# checks if requested user to create, pavi, exists
# awards points when user is created

if id "pavi" &>/dev/null; then
	# pass, pavi exists
	echo "user exists"
	exit 0
else
	# fail, pavi does not exists
	echo "user does not exist"
	exit 1
fi
