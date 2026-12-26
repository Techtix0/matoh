#! /usr/bin/env bash
main() {
	# Raise error if no arguments passed
	if [[ $# -eq 0 ]]; then
		echo "No arguments supplied" 1>&2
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
	    *) print_help
	       exit 1 ;;
	  esac
	done

	# Check if file is valid
	check_file "${1}"

	# TODO: temporary print all lines in file
	while read -r line; do
		echo "${line}"
	done < "${1}"
}

# Print the help page
print_help() {
	echo "TODO: create help page"
}

# Checks if file exists and if it is valid markdown
check_file() {
	# Check if the file exists
	if [[ ! -f "${1}" ]]; then
		echo "Couldn't find ${1}" 1>&2
		exit 1
	fi

	# Check if the file has the .md extension
	# Print a yellow warning when not markdown
	pattern=".*\.md"
	if [[ ! "${1}" =~ $pattern ]]; then
		color_yellow="\033[0;33m"
		color_reset="\033[0;0m"
		echo -e "${color_yellow}WARNING: ${1} doesn't have the markdown extension${color_reset}" 1>&2
	fi
}

# Call the main function with all CLI arguments
main "${@}"

