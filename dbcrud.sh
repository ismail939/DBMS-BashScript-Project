#!/usr/bin/env bash

source lib/validate.sh

create_db(){
	read -rp "Enter the database's name : " name
	validate_name "$name"
	if [[  $? == 0 ]]; then
	       mkdir -p databases/"$name"
	       if [[ $? == 0 ]]; then
	       		echo "Database $name was created successfully !"
	       		return 0
		else
			echo "Error : Database $name already exists "
			return 1
		fi
        else
 		print_name_rules database	
		return 1	
	fi
}
