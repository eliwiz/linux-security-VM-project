#!/bin/bash

# POINTS : 20

FILE="/root/question2.txt"
PHRASE="/home/iroh/teaRecipes.py"

if sudo grep -qF "$PHRASE" "$FILE"; then
	echo "correct answer for question 2"
	exit 0
else
	echo "question 2 does not have correct answer"
	exit 1
fi
