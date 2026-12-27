#!/usr/bin/env bash
source dbcrud.sh
PS3="DBMS > "

echo "================================="
echo "         Welcome to Our DBMS"
echo "================================="
echo "Please choose one of the following operations:"
select option in "Create Database" "List Databases" "Connect Database" "Drop Database" "Exit";
do
	case "$option" in
		"Create Database")
			while true
			do
				create_db
				if [[ $? -eq 0 ]]; then
					break
				fi
			done
			;;
		"List Databases")
			list_dbs;
			;;
		"Connect Database")
			echo "connecting to database";
			;;
		"Drop Database")
			drop_db;
			;;
		"Exit")
			echo "exiting... ";
			break
			;;
		*)
			echo "invalid option"
			;;
	esac
done


