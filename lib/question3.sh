#!/bin/bash
# POINTS : 10

FILE="/root/question3.txt"
PHRASE="Mirai"

if sudo grep -qF "$PHRASE" "$FILE"; then
	echo "question 3 has been correctly answered!"
	exit 0
else
	echo "question 3 is still unanswered"
	exit 1
fi
