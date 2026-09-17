#!/bin/bash

# POINTS : 5

# forensic question number 1, asking what version of ubuntu is running on the current VM
# awards points for 'Ubuntu 24.04.4 LTS N'

FILE="/root/question1.txt"
PHRASE="Ubuntu 24.04.4 LTS N"

if sudo grep -qF "$PHRASE" "$FILE"; then
	echo "phrase found for question 1!"
	exit 0
else
	echo " question 1 does not have correct answer"
	exit 1
fi
