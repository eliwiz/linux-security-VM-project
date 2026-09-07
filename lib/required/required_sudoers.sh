#!/bin/bash
# POINTS: -10

# checking if the required sudoers still have sudo access
# removes points if any users are missing

REQUIRED_SUDOERS=("aang" "katara" "sokka" "toph" "zuko")
missing=()

for user in "${REQUIRED_SUDOERS[@]}"; do
	if ! id -nG "$user" 2>/dev/null | grep -qw sudo; then
		missing+=("$user")
	fi
done

if [ ${#missing[@]} -eq 0 ]; then
	echo "all required sudoers have access"
	exit 0
else
	echo "missing required sudo: ${missing[*]}"
	exit 1
fi
