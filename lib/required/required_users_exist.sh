#!/bin/bash
# POINTS: -10

# checking if all required users exist
# removes points if a user is missing

USERS_TO_CHECK=("aang" "katara" "sokka" "toph" "zuko" "korra" "kyoshi" "iroh" "suki")
missing=()

for user in "${USERS_TO_CHECK[@]}"; do
	id "$user" &>/dev/null || missing+=("$user")
done

if [ ${#missing[@]} -eq 0 ]; then
	# all necessary users still exist
	echo "All required users exist"
	exit 0
else
	# missing users
	echo "Missing users: ${missing[*]}"
	exit 1
fi
