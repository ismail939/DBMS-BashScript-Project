#!/usr/bin/env bash
source dbcrud.sh
PS3="DBMS > "

print_line() {
        local count="${1:-33}"
        local ch="${2:-=}"
        printf '%*s\n' "$count" '' | tr ' ' "$ch"
}

options=("Create Database" "List Databases" "Connect Database" "Drop Database" "Exit")
print_header(){
	print_line "${#title}"
        echo "Please choose one of the following operations:"
        print_line "${#title}"
}

print_welcome(){
	title="             Welcome to Our DBMS              "
        print_line "${#title}"
        echo "${title}"
        print_line "${#title}"

}
print_menu(){
	print_header;	
	local i=1
	for option in "${options[@]}"; do
		echo "${i}) $option"
		((i++))
	done	
}

print_welcome;
print_header;
select option in "${options[@]}";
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
			connect_to_db;
			print_menu;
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


