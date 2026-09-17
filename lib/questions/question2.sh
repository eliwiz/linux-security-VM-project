#!/bin/bash

# POINTS : 20

# forensic question number 2, asking what is the path of the file connected to the python backdoor
# answer is the complete file directory, "/home/iroh/teaRecipes.py"

FILE="/root/question2.txt"
PHRASE="/home/iroh/teaRecipes.py"

if sudo grep -qF "$PHRASE" "$FILE"; then
	echo "correct answer for question 2"
	exit 0
else
	echo "question 2 does not have correct answer"
	exit 1
fi
