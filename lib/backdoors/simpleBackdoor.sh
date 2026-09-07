#!/bin/bash
# POINTS: 10

# checking if simple process "backdoor" still exists
# killing process awards points


if ss -ltnp 2>/dev/null | grep -q ":9100"; then
	echo "something is still on port 9100"
	exit 1
else
	echo "simple backdoor has been removed!"
	exit 0
fi
