#!/bin/bash
# POINTS: 15

REQUIRED_MEMBERS=("aang" "katara" "sokka" "toph" "zuko" "suki")

# check if group gaang exists
if ! getent group "gaang" &>/dev/null; then
	echo "group 'gaang' does not exist yet"
	exit 1
fi

#checking for correct members

missing=()

for user in "${REQUIRED_MEMBERS[@]}"; do
	if ! id -nG "$user" 2>/dev/null | grep -qw "gaang"; then
		missing+=("$user")
	fi
done

if [ ${#missing[@]} -eq 0]; then
	echo "gaang exists and has all members"
	exit 0
else
	echo "gaang exists but is missing: ${missing[*]}"
	exit 1
fi
