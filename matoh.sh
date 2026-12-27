#! /usr/bin/env bash
color_yellow="\e[0;33m"
color_green="\e[0;32m"
color_red="\e[0;31m"
color_reset="\e[0;0m"

main() {
	# Raise error if no arguments passed
	if [[ $# -eq 0 ]]; then
		echo -e "${color_red}No arguments given${color_reset}" 1>&2
		exit 1
	fi

	# Parse options
	# Any flag follwed by `:` is expected to have an argument
	while getopts 'ho:' flag; do
	  case "${flag}" in
			# TODO: implement output file option
	    o) local output_file="${OPTARG}" ;;
			h) print_help 
				 exit 0;;
	    *) exit 1 ;;
	  esac
	done
	# Remove any options and parameters after handling them
	shift $((OPTIND - 1))

	# Check if file is valid
	check_file "${1}"
	local file="${1}"

	# Create output file
	create_output_file "${output_file}"
	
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
		echo -e "${color_red}Couldn't find '${1}'${color_reset}" 1>&2
		exit 1
	fi

	# Check if the file has the .md extension
	# Print a yellow warning when not markdown
	local pattern=".*\.md"
	if [[ ! "${1}" =~ $pattern ]]; then
		echo -e "${color_yellow}${1} doesn't have the markdown extension${color_reset}" 1>&2
	fi
}

create_output_file() {
	local output_file="${1}"
}

convert_to_html() {
	local file="${1}"

	# Markdown regex patterns
	local heading1_pattern="^# .*"
	local heading2_pattern="^## .*"
	local heading3_pattern="^### .*"
	local heading4_pattern="^#### .*"
	local heading5_pattern="^##### .*"
	local heading6_pattern="^###### .*"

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

