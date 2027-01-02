#!/usr/bin/env bash

source lib/validate.sh
source lib/tables.sh



create_db(){
	read -rp "Enter the database's name: " name
	validate_name "$name"
	if [[  $? == 0 ]]; then
	       mkdir -p databases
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
	mkdir -p databases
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


connect_to_db(){
	read -rp "Enter the database name you want to connect to: " name
	if [[ $name == "" ]]; then
		echo "Database name can't be empty"
		return 1
	fi
	if [[ ! -d ./databases/"$name" ]]; then
                echo "Database '$name' doesn't exist"
                return 1;
        else
       		# database exists
		PS3+="$name > "
		echo "Connected to database $name successfully!"
		show_tables_menu $name;
		return 0;
       	fi

}



drop_db(){
	read -rp "Enter the database name you want to drop: " name
	if [[ $name == "" ]]; then
                echo "Database name can't be empty"
                return 1
        fi
	if [[ ! -e ./databases/"$name" ]]; then
		echo "Database '$name' doesn't exist"
		return 1;
	else
		read -rp "Are you sure you want to drop database $name  [y/n]: " ch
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
