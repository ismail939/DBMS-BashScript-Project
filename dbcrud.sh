#!/usr/bin/env bash

source lib/validate.sh

create_db(){
	read -rp "Enter the database's name : " name
	validate_name "$name"
	if [[  $? == 0 ]]; then
	       mkdir databases/"$name" 2> /dev/null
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

list_dbs(){
	dbs=($(ls ./databases))
	if [[ ${#dbs[@]} -eq 0 ]]; then
		echo "No databases exist"
	else
		for db in ${dbs[@]}
		do
			echo $db
		done
	fi
	return 0;
}



drop_db(){
	read -rp "Enter the database name you want to drop : " name
	if [[ ! -e ./databases/"$name" ]]; then
		echo "Database '$name' doesn't exist"
		return 1;
	else
		read -rp "Are you sure you want to drop database $name  [y/n] : " ch
		if [[ $ch != y ]]; then
		       echo "You didn't confirm to drop the database $name "
	       	       echo "Aborting ..."
			return 2;
	 	else
			rm -rf ./databases/$name
			echo "database $name was dropped successfully !"
			return 0;
		fi
	fi		
}
