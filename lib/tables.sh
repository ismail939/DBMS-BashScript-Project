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
					return 2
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
	read -rp "Enter the name of the Table you want to drop: " table_name
	if [[ ! -e $path/"$table_name".meta ]]; then
		echo "Table '$table_name' doesn't exist"
		return 1;
	else
		read -rp "Are you sure you want to drop Table $table_name [y/n]: " ch
		if [[ $ch != y ]]; then
			echo "You didn't confirm to drop Table $table_name"
			echo "Aborting ..."
			return 2;
		else 
			rm -rf $path/$table_name.meta $path/$table_name.data
			echo "Table $table_name was dropped successfully !"
			return 0;
		fi
	fi

}

insert_into_table(){
	database_name=$1
	path="databases/$database_name"
	read -rp "Enter the name of the Table you want to insert into: " table_name
	meta="$path/$table_name.meta"
	data="$path/$table_name.data"
	if [[ ! -e $meta ]]; then
		echo "Error: Table '$table_name' doesn't exist"
		return 1
	fi
	row=()
	i=0
	while IFS=':' read -r -u 3 name type;
        do
		while true;
		do
        		  if [[ $i == 0 ]]; then
				read -rp "Enter value for column $name ($type) (PK): " value
			  	if [[ ! -n "$value" ]]; then
					echo "Error: Primary key can't be empty" 	 
					continue
		 	  	fi
				if [[ $type == INT ]]; then
				      validate_int_value "$value"
			      		if [[ $? == 1 ]]; then
						continue;		
					fi
					value=$(( ${BASH_REMATCH[1]}10#${BASH_REMATCH[2]} ))
				else
					validate_string_value "$value"
					if [[ $? == 1 ]]; then 
						continue;
					fi
				fi
				if cut -d, -f1 "$data" | grep -Fxq -- "$value"; then
		                	 echo "Primary key already exists"; 
					 continue
                		fi
				i=1;
			   else
				read -rp "Enter value for column $name ($type): " value
				   if [[ $type == INT ]]; then
                                      validate_int_value "$value"
                                        if [[ $? == 1 ]]; then
                                                continue;
                                        fi
                                        value=$(( ${BASH_REMATCH[1]}10#${BASH_REMATCH[2]} ))
                                else
                                        validate_string_value "$value"
                                        if [[ $? == 1 ]]; then
                                                continue;
                                        fi
                                fi

			   fi

			   row+=("$value")
			   break
		done
        done 3< <(tail -n +2 "$meta")
	(IFS=,; echo "${row[*]}") >> "$data"
   	echo "Row Inserted Successfully!"
	return 0;
}

show_table() {
    local meta="$1.meta"
    local data="$1.data"

    local columns
    columns=$(head -n 1 "$meta")

    local header
    header=$(tail -n +2 "$meta" | cut -d: -f1 | paste -sd,)
    {	
	echo "$header"
        cat "$data"
	} | column -s, -t
	if [[ ! -s $data ]]; then
		echo "No rows found :("
	fi
}

select_from_table(){
	database_name=$1
	read -rp "Enter the table name: " table_name
        data_path="databases/$database_name/$table_name.data"
        meta_path="databases/$database_name/$table_name.meta"
       
        if [[ ! -e $data_path || ! -e $meta_path ]]; then
           echo "Error: Table $table_name does not exist!"
	   return 1
	fi
	show_table "./databases/$database_name/$table_name"
}
delete_from_table(){
	database_name=$1
	path="databases/$database_name"

	read -rp "Enter the name of the table you want to delete from: " table_name
	meta="$path/$table_name.meta"
	data="$path/$table_name.data"
	if [[ ! -f $meta ]]; then
		echo "Error: Table '$table_name' doesn't exist"
		return 1
	fi
	IFS=':' read -r pk_name pk_type < <(sed -n '2p' "$meta")
	read -rp "Enter $pk_name ($pk_type) of the row to delete: " pk

	if [[ $pk_type == INT ]]; then
		validate_int_value "$pk"
		if [[ $? != 0 ]]; then
			return 1
		fi
		pk=$(( ${BASH_REMATCH[1]}10#${BASH_REMATCH[2]} ))
	fi
	if ! cut -d, -f1 "$data" | grep -Fxq -- "$pk"; then
		echo "Error: no row with $pk_name = $pk"
		return 1;
	fi
	pk="$pk" awk -F, '
	BEGIN {
		key = ENVIRON["pk"] ""
	}
	{
		if ($1 "" != key)
			print $0
	}
	' "$data" > "$data.tmp" && 
		mv -- "$data.tmp" "$data" &&
		echo "Row Deleted Successfully!"
}

update_row(){
	database_name=$1
        path="databases/$database_name"

        read -rp "Enter the name of the table you want to update: " table_name
        meta="$path/$table_name.meta"
        data="$path/$table_name.data"
        if [[ ! -f $meta ]]; then
                echo "Error: Table '$table_name' doesn't exist"
                return 1
        fi
        IFS=':' read -r pk_name pk_type < <(sed -n '2p' "$meta")
        read -rp "Enter $pk_name ($pk_type) of the row to update: " pk

        if [[ $pk_type == INT ]]; then
                validate_int_value "$pk"
                if [[ $? != 0 ]]; then
                        return 1
                fi
                pk=$(( ${BASH_REMATCH[1]}10#${BASH_REMATCH[2]} ))
        fi
        if ! cut -d, -f1 "$data" | grep -Fxq -- "$pk"; then
                echo "Error: no row with $pk_name = $pk"
                return 1;
        fi
		
	IFS='|' read -ra columns <<< "$(load_meta "$meta")"
	# now we have columns as [col_name:col_type, ..]
	read -rp "Enter the column name you want to update: " usr_col_name
	idx=-1
	usr_col_type=""
	for ((i=0;i<${#columns[@]};i++)); 
	do
		col_name="${columns[i]%%:*}"
		col_type="${columns[i]#*:}"
		if [[ $col_name == "$usr_col_name" ]]; then
			idx=$((i+1))
			usr_col_type=$col_type	
			break		
		fi

	done
	if [[ $idx == -1  ]]; then
		echo "Error: Column name $usr_col_name doesn't exist!"
		return 1
	fi
	while true; 
	do
		read -rp "Enter the value for this $usr_col_name ($usr_col_type): " value
		if [[ $usr_col_type == INT ]]; then
                        validate_int_value "$value"
                        if [[ $? == 1 ]]; then 
				continue;
                        fi
            	        value=$(( ${BASH_REMATCH[1]}10#${BASH_REMATCH[2]} ))
                else
                        validate_string_value "$value"
                        if [[ $? == 1 ]]; then
				continue;
			fi
		fi
		if [[ $value == ""  ]]; then
			echo "Error: Primary Key can't be emtpy!"
			continue;
		fi
		if [[ $idx -eq 1 && "$value" != "$pk" ]]; then
                        if cut -d, -f1 "$data" | grep -Fxq -- "$value"; then
                                echo "Error: Primary key '$value' already exists!"
                                continue
                        fi
                fi

		break;
	done

        pk="$pk" idx="$idx" value="$value" awk -F, '
        BEGIN {
		OFS = ","
                key = ENVIRON["pk"] ""
		idx = ENVIRON["idx"]
	       	value = ENVIRON["value"] ""	
        }
        {
                if ($1 "" == key)
			$idx = value
                        print $0
        }
        ' "$data" > "$data.tmp" &&
                mv -- "$data.tmp" "$data" &&
                echo "Row Updated Successfully!"
	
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
					if [[ $? -ne 1 ]]; then
						break;
					fi
					
				done

                                ;;
                        "List Tables")
                                	list_tables $database_name;
                                ;;
                        "Drop Table")
                                	drop_table $database_name;
                                ;;
                        "Insert into Table")
                                	insert_into_table $database_name;
                                ;;
                        "Select from Table")
                                	select_from_table $database_name
                                ;;
                        "Delete from Table")
                                	delete_from_table $database_name 
                                ;;
                        "Update Row")
					update_row $database_name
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



