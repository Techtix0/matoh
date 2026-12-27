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

  local output_file
	# Parse options
	# Any flag follwed by `:` is expected to have an argument
	while getopts 'ho:' flag; do
	  case "${flag}" in
	    o) output_file="${OPTARG}" ;;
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
		local file_base_name="${file%.*}"
		local output_file="${file_base_name}.html"
	fi

	# Create output file
	create_output_file "${output_file}"
	
	# Convert file to HTML
	convert_to_html "${file}" "${output_file}"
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
	local html_start='<!DOCTYPE html>
<html lang="en">
<head>
	<meta charset="UTF-8">
	<meta name="viewport" content="width=device-width, initial-scale=1.0">
	<meta name="description" content="">
	<title></title>
	<link rel="stylesheet" href="css/style.css">
</head>
<body>'

	echo "${html_start}" > "${output_file}"
}

convert_to_html() {
	local file="${1}"
	local output_file="${2}"

	local html_end='</body>
</html>'
	
	# Markdown regex patterns
	local HEADING1_PATTERN="^# .*"
	local HEADING2_PATTERN="^## .*"
	local HEADING3_PATTERN="^### .*"
	local HEADING4_PATTERN="^#### .*"
	local HEADING5_PATTERN="^##### .*"
	local HEADING6_PATTERN="^###### .*"
	local UNORDERED_LIST_ITEM_PATTERN="^\s*- [^\[]"

	local converted_line
	local unordered_list_started=false
	local number_of_leading_whitespaces
	while IFS= read -r line; do
		# Close ordered list if it has been initialized previously
		if [[ $unordered_list_started == true ]] && [[ ! "${line}" =~ $UNORDERED_LIST_ITEM_PATTERN ]]; then
			echo "</ul>" >> "${output_file}"
			unordered_list_started=false
		fi

		# Identify headings
		if [[ "${line}" =~ $HEADING1_PATTERN ]]; then
			converted_line="$(echo "${line}" | sed -e "s/^# /<h1>/")</h1>"
			echo "${converted_line}" >> "${output_file}"

		elif [[ "${line}" =~ $HEADING2_PATTERN ]]; then
			converted_line="$(echo "${line}" | sed -e "s/^## /<h2>/")</h2>"
			echo "${converted_line}" >> "${output_file}"
			
		elif [[ "${line}" =~ $HEADING3_PATTERN ]]; then
			converted_line="$(echo "${line}" | sed -e "s/^### /<h3>/")</h3>"
			echo "${converted_line}" >> "${output_file}"
			
		elif [[ "${line}" =~ $HEADING4_PATTERN ]]; then
			converted_line="$(echo "${line}" | sed -e "s/^#### /<h4>/")</h4>"
			echo "${converted_line}" >> "${output_file}"
			
		elif [[ "${line}" =~ $HEADING5_PATTERN ]]; then
			converted_line="$(echo "${line}" | sed -e "s/^##### /<h5>/")</h5>"
			echo "${converted_line}" >> "${output_file}"
			
		elif [[ "${line}" =~ $HEADING6_PATTERN ]]; then
			converted_line="$(echo "${line}" | sed -e "s/^###### /<h6>/")</h6>"
			echo "${converted_line}" >> "${output_file}"
			
		# Identify lists
		elif [[ "${line}" =~ $UNORDERED_LIST_ITEM_PATTERN ]]; then
			# Initialize unordered list
			number_of_leading_whitespaces=$(echo "${line}" | awk -F '[^ ].*' '{print length($1)}')
			echo "${number_of_leading_whitespaces}"

			if [[ $unordered_list_started == false ]] && [[ ${number_of_leading_whitespaces} > peek ]] ; then
				echo "<ul>" >> "${output_file}"
				unordered_list_started=true
				push ${number_of_leading_whitespaces}
			fi

			converted_line="$(echo "${line}" | sed -e "s/- /<li>/")</li>"
			echo "${converted_line}" >> "${output_file}"

		else
			echo "${line}" >> "${output_file}"
		fi
	done < "${file}"

	# TODO: inline elements like bold, strikethrough, highlighted text, links and code snippets.
	# TODO: ordered and unordered lists.
	# TODO: code blocks, quote blocks
	
	# finish off html file
	echo "${html_end}" >> "${output_file}"
}

# Print the help page
print_help() {
	echo "TODO: create help page"
}

# Stack implementation stolen from stackoverflow
push() { stack+=("$@"); }
peek() { printf %s\\n "${stack[-1]}"; }
pop() { peek; unset 'stack[-1]'; }
stack=()

# Call the main function with all CLI arguments
main "${@}"

