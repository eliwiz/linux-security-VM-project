#!/bin/bash
# POINTS: 15

# if python backdoor still exists, which is posing as fake antivirus service
# awarding points both port and file is still there

FAILURES=()

if ss -ltnp 2>/dev/null | grep -q ":4444"; then
	FAILURES+=("Something still on port 4444")
fi

if systemctl list-unit-files 2>/dev/null | grep -q "antivirus"; then
	FAILURES+=("antivirus service still exists")
fi

if [ -f /home/iroh/teaRecipes.py ]; then
	FAILURES+=("file still present")
fi

if [ ${#FAILURES[@]} -eq 0 ]; then
	echo "python backdoor fully removed"
	exit 0
else
	echo "python backdoor check failed:"
	printf ' -%s\n' "${FAILURES[@]}"
	exit 1
fi
