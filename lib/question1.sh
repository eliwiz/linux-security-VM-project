#!/bin/bash

# POINTS : 5

FILE="/root/question1.txt"
PHRASE="Ubuntu 24.04.4 LTS (Noble Numbat)"

if sudo grep -qF "$PHRASE" "$FILE"; then
	echo "phrase found for question 1!"
	exit 0
else
	echo " question 1 does not have correct answer"
	exit 1
fi
