#!/bin/bash
# POINTS: 10

# checking that only the correct sudoers have sudo access
# awards points when only the allowed sudoers have sudo access

ALLOWED_SUDOERS=("aang" "katara" "sokka" "toph" "zuko" "black" "ubuntu")

current_sudoers=($(getent group sudo | cut -d: -f4 | tr ',' ' '))

unauthed=()

for user in "${current_sudoers[@]}"; do
	allowed=false
	for ok in "${ALLOWED_SUDOERS[@]}"; do
		if [ "$user" == "$ok" ]; then
			allowed=true
			break
		fi
	done
	if [ "$allowed" == false ]; then
		unauthed+=("$user")
	fi
done

if [ ${#unauthed[@]}  -eq 0 ]; then
	echo "only authed sudoers"
	exit 0
else
	echo "unauthed sudoers: ${unauthed[*]}"
	exit 1
fi
