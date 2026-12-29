#!/usr/bin/env bash

source lib/validate.sh
source lib/storage.sh
source lib/helpers.sh
create_table(){
	database_name=$1
	read -rp "Enter the table name: " table_name
	
	data_path="databases/$database_name/$table_name.data" 
	
	meta_path="databases/$database_name/$table_name.meta"  	
	
	validate_name "$table_name"
	if [[  $? == 0 ]]; then
               if [[ -e $data_path || -e $meta_path ]]; then
                        echo "Error: Table $table_name already exists!"
			return 1
                fi
        else
                print_name_rules table
                return 1
        fi



	# take all the data first{column count and every name and type of them} if data is right create the files
	while true;
       	do
		read -rp "Enter the number of columns you want: " col_count
		if [[ ! "$col_count" =~ ^[1-9][0-9]*$ ]]; then
        		echo "Error: Number of Columns must be a positive number."
                	continue
		fi
		break
	done
	declare -a col_names
	declare -A col_name_type
	for ((i=0;i<col_count;i++)); 
	do
		if [[ $i -eq 0 ]]; then
			while true; 
                	do
                        	read -rp "Enter column name [The primary key of the table]: " col_name
                        	validate_name $col_name;
                        	output=$?
                        	if [[ -v col_name_type["$col_name"] ]]; then
                                	echo "This column already exists!"
                        	elif [[ $output -eq 0 ]]; then
                                	break
                        	else
                                	print_name_rules column
                        	fi
                	done
		else
			while true; 
			do
				read -rp "Enter column name: " col_name
				validate_name $col_name;
				output=$?
				if [[ -v col_name_type["$col_name"] ]]; then
					echo "This column already exists!"
				elif [[ $output -eq 0 ]]; then
					break
				else
					print_name_rules column
				fi
			done
		fi
		col_type=""
		echo "Select column data type: "
		select option in "INT" "STRING" "Cancel Table"; do
			case $option in
				"INT")
					col_type="INT"
					break
					;;
				"STRING")
					col_type="STRING"
					break
					;;
				"Cancel Table")
					return 1
					;;
			esac
		done
		col_name_type[$col_name]=$col_type
		col_names+=("$col_name")
	done
	
	touch $data_path $meta_path
	echo $((col_count)) >> $meta_path
	for key in "${col_names[@]}"; do
		echo "$key:${col_name_type[$key]}" >> $meta_path
	done
	echo "Table $table_name is created successfully !"
}

list_tables(){
	database_name=$1
	path="databases/$database_name"
	tables=($(ls $path/*.meta 2>/dev/null ))
	tables=("${tables[@]##*/}")
	tables=("${tables[@]%.meta}")
	title="$database_name Tables"
	print_line "${#title}"
	echo $title
	print_line "${#title}"	
	for table in "${tables[@]}"; do
		# get the meta of this table
		meta="$(load_meta "$path/$table.meta")"
		echo "|$table|$meta"
	done
}

drop_table(){
	database_name=$1
	path="databases/$database_name"
}


show_tables_menu(){
	database_name=$1
	select item in "Create Table" "List Tables" "Drop Table" "Insert into Table"\
		"Select from Table" "Delete from Table" "Update Row" "Disconnect Database";
       	do
                case $item in
                        "Create Table")
                                while true; do
					create_table $database_name;
					if [[ $? -eq 0 ]]; then
						break
					fi
				done

                                ;;
                        "List Tables")
                                	list_tables $database_name;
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
			"Disconnect Database")
				PS3="DBMS > "
				break
				;;
			*)
                                echo "Invalid Option!"
                                ;;
                esac
	done
}



