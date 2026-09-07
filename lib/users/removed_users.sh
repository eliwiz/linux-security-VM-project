#!/bin/bash
# POINTS: 10

# checking if all unauthorized users have been removed from the device
# awards points once they have all been removed

SHOULD_BE_DELETED=("azula" "appa" "flameo_hot_man" "admin" "cabbage" "momo" "ozai")
still_exists=()

for user in "${SHOULD_BE_DELETED[@]}"; do
	id "$user" &>/dev/null && still_exists+=("$user")
done

if [ ${#still_exists[@]} -eq 0 ]; then
	# all users are removed
	echo "All users removed"
	exit 0
else
	 # unauthorized users still exist
	echo "Users still exist: ${still_exists[*]}"
	exit 1
fi
