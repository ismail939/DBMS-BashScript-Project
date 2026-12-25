#!/usr/bin/env bash

# function to validate any name (database, table, col)
validate_name(){
	name=$1
	pattern="^[a-zA-Z_][a-zA-Z0-9_]{0,63}$"
	if [[ "$name" =~ $pattern ]]; then
		return 0
	else
		return 1
	fi
}

print_name_rules(){
	echo "Error: $1 name must follow the next rules:" 
	echo "- begin with _ or a letter"
	echo "- size between 1 to 64 characters"
	echo "- have no spaces or special characters"
}

validate_string_value(){
	value=$1
	if [[ "$value" == *","* || "$value" == *'"'* || "$value" == *'\'*  ]]; then
		echo "Error: Strings can't have commas, double quotes or backslashes"
		return 1
	fi
		
		
}

validate_int_value(){
	value=$1
	pattern="^[-]?[0-9]+$"
	if [[ "$value" =~ $pattern ]]; then
		return 0
	else
		echo "Error: Enter a valid number!"
		return 1
	fi
}

