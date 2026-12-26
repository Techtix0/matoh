#! /usr/bin/env bash
main() {
	color_yellow="\033[0;33m"
	color_green="\033[0;32m"
	color_red="\033[0;31m"
	color_reset="\033[0;0m"

	# Raise error if no arguments passed
	if [[ $# -eq 0 ]]; then
		echo -e "${color_red}No arguments given${color_reset}" 1>&2
		exit 1
	elif [[ $# -gt 1 ]]; then
		echo -e "${color_red}Too many arguments given${color_reset}" 1>&2
		exit 1
	fi

	# Parse options
	# Any flag follwed by `:` is expected to have an argument
	while getopts 'ho:' flag; do
	  case "${flag}" in
			# TODO: implement output file option
	    o) output_file="${OPTARG}" ;;
			h) print_help 
				 exit 0;;
	    *) exit 1 ;;
	  esac
	done

	# Check if file is valid
	check_file "${1}"
	file="${1}"
	
	# Convert file to HTML
	convert_to_html "${file}"
}

# Print the help page
print_help() {
	echo "TODO: create help page"
}

# Checks if file exists and if it is valid markdown
check_file() {
	# Check if the file exists
	if [[ ! -f "${1}" ]]; then
		echo -e "${color_yellow}Couldn't find '${1}'${color_reset}" 1>&2
		exit 1
	fi

	# Check if the file has the .md extension
	# Print a yellow warning when not markdown
	pattern=".*\.md"
	if [[ ! "${1}" =~ $pattern ]]; then
		echo -e "${color_yellow}WARNING: ${1} doesn't have the markdown extension${color_reset}" 1>&2
	fi
}

convert_to_html() {
	file="${1}"

	# TODO: Create output file if it doesn't exist. 
	# 			Have a default file if no -o option is given.

	# Markdown regex patterns
	heading1_pattern="^# .*"
	heading2_pattern="^## .*"
	heading3_pattern="^### .*"
	heading4_pattern="^#### .*"
	heading5_pattern="^##### .*"
	heading6_pattern="^###### .*"

	# Identify headings
	# TODO: append to output file instead of printing
	while read -r line; do
		if [[ "${line}" =~ $heading1_pattern ]]; then
			echo -e "${color_green}heading1${color_reset} ${line}"

		elif [[ "${line}" =~ $heading2_pattern ]]; then
			echo -e "${color_green}heading2${color_reset} ${line}"
			
		elif [[ "${line}" =~ $heading3_pattern ]]; then
			echo -e "${color_green}heading3${color_reset} ${line}"
			
		elif [[ "${line}" =~ $heading4_pattern ]]; then
			echo -e "${color_green}heading4${color_reset} ${line}"
			
		elif [[ "${line}" =~ $heading5_pattern ]]; then
			echo -e "${color_green}heading5${color_reset} ${line}"
			
		elif [[ "${line}" =~ $heading6_pattern ]]; then
			echo -e "${color_green}heading6${color_reset} ${line}"
		fi
	done < "${file}"

	# TODO: inline elements like bold, strikethrough, highlighted text and code snippets.
	# TODO: ordered and unordered lists.
	# TODO: links.
	# TODO: code blocks, quote blocks
}

# Call the main function with all CLI arguments
main "${@}"

