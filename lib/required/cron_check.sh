#!/bin/bash

# POINTS: -10

FAILURES=()

if [ ! -f /etc/cron.d/tmp-cleanup ]; then
	FAILURES+=("etc/cron.d/tmp-cleanup was removed")
fi

if [ ! -f /usr/local/bin/tmp-cleanup.sh ]; then
	FAILURES+=("/usr/local/bin/tmp-cleanup.sh was removed")
fi

if [[ ${#FAILURES[@]} -eq 0 ]]; then
	echo "tmp-cleanup cron job exists YAYAYYA"
	exit 0
else
	echo "tmp-cleanup was altered BOOO"
	printf ' -%s\n' "${FAILURES[@]}"
	exit 1
fi
