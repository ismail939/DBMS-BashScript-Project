#!/usr/bin/env bash

load_meta(){
	file=$1
	[[ -f $file ]] || return 1
	col_names=()
	col_types=()

	while IFS=':' read -r name type; do
    		col_names+=("$name")
    		col_types+=("$type")
	done < <(tail -n +2 "$file")
	result=""
	for ((i=0;i<${#col_names[@]};i++)); do
		result+="${col_names[i]}:${col_types[i]}|"
	done
	echo "$result"

}
