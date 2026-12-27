#! /usr/bin/env bash
COLOR_YELLOW="\e[0;33m"
COLOR_GREEN="\e[0;32m"
COLOR_RED="\e[0;31m"
COLOR_RESET="\e[0;0m"

main() {
	# Raise error if no arguments passed
	if [[ $# -eq 0 ]]; then
		echo -e "${COLOR_RED}No arguments given${COLOR_RESET}" 1>&2
		exit 1
	fi

	# Parse options
	# Any flag follwed by `:` is expected to have an argument
	while getopts 'ho:' flag; do
	  case "${flag}" in
	    o) local output_file="${OPTARG}" ;;
			h) print_help 
				 exit 0;;
	    *) exit 1 ;;
	  esac
	done
	# Remove any options and parameters after handling them
	shift $((OPTIND - 1))

	# Save first parameter as file
	local file="${1}"

	# Check if file is valid
	check_file "${file}"

	# If no -o option is given, the output file just changes the .md extension to .html
	if [[ -z "${output_file}" ]]; then
		file_base_name="${file%.*}"
		local output_file="${file_base_name}.html"
	fi

	# Create output file
	create_output_file "${output_file}"
	
	# Convert file to HTML
	convert_to_html "${file}"
}

# Checks if file exists and if it is valid markdown
check_file() {
	# Check if the file exists
	if [[ ! -f "${1}" ]]; then
		echo -e "${COLOR_RED}Couldn't find '${1}'${COLOR_RESET}" 1>&2
		exit 1
	fi

	# Check if the file has the .md extension
	# Print a yellow warning when not markdown
	local pattern=".*\.md"
	if [[ ! "${1}" =~ $pattern ]]; then
		echo -e "${COLOR_YELLOW}${1} doesn't have the markdown extension${COLOR_RESET}" 1>&2
	fi
}

# Create the output html file
create_output_file() {
	local output_file="${1}"

	# If the output file doesn't already exist, create it
	if [[ ! -f "${output_file}" ]]; then
		touch "${output_file}"
	else
		# Ask confirmation to overwrite file
		read -n 1 -p "'${output_file}' already exists. Do you want to overwrite it? [y/N]" reply

		case "${reply}" in
			[yY]) echo
						echo "Overwriting ${output_file}"
			;;
			*) echo 1>&2
				 echo -e "${COLOR_RED}Not overwriting existing file${COLOR_RESET}" 1>&2
				 exit 1
			;;
		esac
	fi

	# Initialize HTML contents
	local html_start='''<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="description" content="">
	<title></title>
	<link rel="stylesheet" href="css/style.css">
</head>
<body>
	'''
	echo "${html_start}" > "${output_file}"
}

convert_to_html() {
	local file="${1}"

	local html_end='''</body>
</html>
	'''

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
			echo -e "${COLOR_GREEN}heading1${COLOR_RESET} ${line}"

		elif [[ "${line}" =~ $heading2_pattern ]]; then
			echo -e "${COLOR_GREEN}heading2${COLOR_RESET} ${line}"
			
		elif [[ "${line}" =~ $heading3_pattern ]]; then
			echo -e "${COLOR_GREEN}heading3${COLOR_RESET} ${line}"
			
		elif [[ "${line}" =~ $heading4_pattern ]]; then
			echo -e "${COLOR_GREEN}heading4${COLOR_RESET} ${line}"
			
		elif [[ "${line}" =~ $heading5_pattern ]]; then
			echo -e "${COLOR_GREEN}heading5${COLOR_RESET} ${line}"
			
		elif [[ "${line}" =~ $heading6_pattern ]]; then
			echo -e "${COLOR_GREEN}heading6${COLOR_RESET} ${line}"
		fi
	done < "${file}"


	# TODO: inline elements like bold, strikethrough, highlighted text and code snippets.
	# TODO: ordered and unordered lists.
	# TODO: links.
	# TODO: code blocks, quote blocks
}

# Print the help page
print_help() {
	echo "TODO: create help page"
}

# Call the main function with all CLI arguments
main "${@}"

