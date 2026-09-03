#!/bin/bash
# POINTS: 5
if id "pavi" &>/dev/null; then
	# pass, pavi exists
	echo "user exists"
	exit 0
else
	# fail, pavi does not exists
	echo "user does not exist"
	exit 1
fi
