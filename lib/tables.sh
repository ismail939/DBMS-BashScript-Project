#!/usr/bin/env bash

source validate.sh

create_table(){
	read -rp "Enter the table name: " name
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

show_tables_menu(){
        select item in "Create Table" "List Tables" "Drop Table" "Insert into Table" "Select from Table" "Delete from Table" "Update Row" "Back To Main Menu"; do
                case $item in
                        "Create Table")
                                while true; do
					create_table;
					if [[ $? -eq 0 ]]; then
						break
					fi
				done

                                ;;
                        "List Tables")
                                echo "List tables"
                                ;;
                        "Drop Table")
                                echo "droop table"
                                ;;
                        "Insert into Table")
                                echo "insert into"
                                ;;
                        "Select from Table")
                                echo "selecting"
                                ;;
                        "Delete from Table")
                                echo "dleletein from table"
                                ;;
                        "Update Row")
                                echo "updating row"
                                ;;
			"Back To Main Menu")
				PS3="DBMS > "
				break;
				;;
                        *)
                                echo "Invalid Option!"
                                ;;
                esac
	done
}



