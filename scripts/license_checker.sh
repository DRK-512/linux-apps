#!/usr/bin/env bash
###############################################################################
# MIT License
#
# Copyright (c) 2027 DRK-512
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
###############################################################################

# Directory names excluded from all license validation and repair.
#
# Matching is case-insensitive and applies to the named directory and all
# descendants.
readonly -a LIBRARY_IGNORE_LIST=(
        build
)

# Display command-line usage information.
usage()
{
        cat << EOF
Usage: $0 [OPTIONS] [TARGET] [MAX_DEPTH]

Checks source files for the required license header.

Options:
  -h, --help    Show this help message
  -f, --fix     Insert missing license headers automatically

Arguments:
  TARGET       File or directory to scan (default: ./)
  MAX_DEPTH    Maximum directory depth to scan (default: unbounded)

Examples:
  $0                            # Check default directory
  $0 --fix ./scripts            # Fix license headers in scripts/
  $0 ./scripts 1                # Check only files directly under scripts/
  $0 ./scripts/example.sh       # Check a single file
  $0 -f ./scripts/example.sh    # Fix a single file
EOF
}

# Accepted format:
#   license_checker.sh
#   license_checker.sh path
#   license_checker.sh path max_depth
#   license_checker.sh --fix path [max_depth]
parse_args()
{
        local positional=()

        while (($# > 0)); do
                case "$1" in
                        -h | --help)
                                usage
                                return 2
                                ;;
                        -f | --fix)
                                FIX_MODE=1
                                shift
                                ;;
                        --)
                                shift

                                # Everything after "--" is positional.
                                while (($# > 0)); do
                                        positional+=("$1")
                                        shift
                                done
                                ;;
                        -*)
                                log_error_no_exit "Unknown option: $1"
                                usage
                                return 1
                                ;;
                        *)
                                positional+=("$1")
                                shift
                                ;;
                esac
        done

        if ((${#positional[@]} > 2)); then
                log_error_no_exit "Expected at most TARGET and MAX_DEPTH"
                usage
                return 1
        fi

        if ((${#positional[@]} >= 1)); then
                TARGET_PATH="${positional[0]}"
        fi

        if ((${#positional[@]} == 2)); then
                if [[ ! ${positional[1]} =~ ^[1-9][0-9]*$ ]]; then
                        log_error_no_exit "MAX_DEPTH must be a positive integer"
                        usage
                        return 1
                fi

                MAX_DEPTH="${positional[1]}"
        fi

        return 0
}

# Return zero if the path is inside an excluded library directory.
#
# The comparison is against complete path components, so a directory named
# "rsccore" is excluded, but a directory named "my-rsccore-tools" is not.
is_ignored_library_path()
{
        local file_path="$1"
        local normalized_path=""
        local ignored_dir=""

        # scan_target() normally supplies absolute canonical paths. Prefixing and
        # suffixing with "/" keeps component matching correct for relative paths
        # and for a directly targeted ignored directory.
        normalized_path="/${file_path#/}"
        normalized_path="${normalized_path%/}/"
        normalized_path="${normalized_path,,}"

        for ignored_dir in "${LIBRARY_IGNORE_LIST[@]}"; do
                if [[ "$normalized_path" == *"/${ignored_dir,,}/"* ]]; then
                        return 0
                fi
        done

        return 1
}

# Verify that the trusted reference-license files exist, are readable, and are not empty.
#
# Return values:
#   0: Both reference files are valid.
#   1: One or both reference files are missing, unreadable, or empty.
license_finder()
{
        local -i invalid_count=0

        # First we check the scirpting license file (for bash, cmake, python) then we look for the c style license (c/c++/rust)
        if [[ ! -f "$SCRIPTING_LICENSE_FILE" ]]; then
                log_error_no_exit "Missing scripting license reference file: $SCRIPTING_LICENSE_FILE"
                invalid_count+=1
        elif [[ ! -r "$SCRIPTING_LICENSE_FILE" ]]; then
                log_error_no_exit "Scripting license reference is not readable: $SCRIPTING_LICENSE_FILE"
                invalid_count+=1
        elif [[ ! -s "$SCRIPTING_LICENSE_FILE" ]]; then
                log_error_no_exit "Scripting license reference is empty: $SCRIPTING_LICENSE_FILE"
                invalid_count+=1
        fi

        if [[ ! -f "$C_STYLE_LICENSE_FILE" ]]; then
                log_error_no_exit "Missing C-style license reference file: $C_STYLE_LICENSE_FILE"
                invalid_count+=1
        elif [[ ! -r "$C_STYLE_LICENSE_FILE" ]]; then
                log_error_no_exit "C-style license reference is not readable: $C_STYLE_LICENSE_FILE"
                invalid_count+=1
        elif [[ ! -s "$C_STYLE_LICENSE_FILE" ]]; then
                log_error_no_exit "C-style license reference is empty: $C_STYLE_LICENSE_FILE"
                invalid_count+=1
        fi

        if ((invalid_count > 0)); then
                return 1
        fi

        return 0
}

# Helper function to check if my specified file can have a shabang like #!/usr/bin/env python3 or bash
# Return zero if the file may have a shebang on line one
allow_shebang()
{
        local file_path="$1"

        case "$file_path" in
                *.sh | *.py)
                        return 0
                        ;;
                *)
                        return 1
                        ;;
        esac
}

# Select the reference-license file applicable to the supplied source file.
#
# This function only selects the reference. It does not validate the contents
# of the source file.
#
# Return values:
#   0: Supported file type; reference path is printed to standard output.
#   1: Unsupported file type.
select_license_reference()
{
        local file_path="$1"
        local base_name=""

        base_name="$(basename -- "$file_path")"

        # File extension for cmake files is .cmake however they also look at CMakeLists.txt
        # So that is why I look at the file first
        case "$base_name" in
                CMakeLists.txt)
                        printf '%s\n' "$SCRIPTING_LICENSE_FILE"
                        return 0
                        ;;
        esac

        case "$file_path" in
                *.sh | *.py | *.cmake | *.gitlab-ci.yml)
                        printf '%s\n' "$SCRIPTING_LICENSE_FILE"
                        return 0
                        ;;
                *.c | *.h | *.cpp | *.hpp | *.rs)
                        printf '%s\n' "$C_STYLE_LICENSE_FILE"
                        return 0
                        ;;
                *)
                        return 1
                        ;;
        esac
}

# Print the byte offset at which a missing license must be inserted.
#
# This function is used only when modifying a file:
#   - Shell and Python files retain a shebang on line one.
#   - The license is inserted immediately after that shebang.
#   - All other licenses are inserted at byte zero.
#
# License validation itself is line-based and does not use this offset.
offset_checker()
{
        local file_path="$1"
        local first_line=""

        if ! allow_shebang "$file_path"; then
                printf '0\n'
                return 0
        fi
        # We need to see if the first line has the shebang or not
        if ! IFS= read -r first_line < "$file_path"; then
                printf '0\n'
                return 0
        fi

        # Remove CR only for shebang detection
        # The byte count below still uses the original file and includes its actual line-ending bytes
        first_line="${first_line%$'\r'}"

        if [[ "$first_line" == '#!'* ]]; then
                head -n 1 -- "$file_path" | wc -c
                return 0
        fi

        printf '0\n'
        return 0
}

# Normalize one line solely for license comparison.
#
# The normalized result is returned through the global REPLY variable.
#
# Permitted representation differences:
#   - CRLF versus LF line endings.
#   - Trailing spaces or tabs removed by source formatters.
#
# Significant content that remains unchanged:
#   - Leading whitespace.
#   - Internal whitespace.
#   - Comment delimiters.
#   - Words and punctuation.
#   - Blank-line placement and line order.
normalize_license_line()
{
        REPLY="${1%$'\r'}"

        # Remove trailing horizontal whitespace one character at a time. Do not use
        # broad whitespace matching because that could accidentally normalize
        # meaningful leading or internal license content.
        while [[ "$REPLY" == *' ' || "$REPLY" == *$'\t' ]]; do
                REPLY="${REPLY%?}"
        done
}

# Compare the approved reference license against the source file line by line.
#
# Placement policy:
#   - Shell and Python files may have a shebang on line one.
#   - When present, the license must begin immediately after the shebang.
#   - Otherwise, the license must begin on line one.
#
# Comparison policy:
#   - License text, punctuation, comment delimiters, leading whitespace,
#     internal whitespace, internal blank lines, and line order must match.
#   - LF and CRLF are treated as equivalent.
#   - Trailing spaces and tabs are ignored because formatters may remove them.
#   - Trailing blank separator lines in the reference are not treated as
#     license content.
#
# Return values:
#   0: The approved license is present in the required location.
#   1: The license is missing, different, or cannot be read.
line_reference_match()
{
        local source_file="$1"
        local reference_file="$2"

        local -a reference_lines=()
        local source_line=""
        local first_source_line=""
        local expected_line=""
        local expected_quoted=""
        local actual_quoted=""
        local source_fd=""
        local -i line_index=0
        local -i reference_count=0
        local -i last_index=0

        if [[ ! -r "$source_file" ]]; then
                log_error_no_exit "Source file is not readable: $source_file"
                return 1
        fi

        if [[ ! -r "$reference_file" || ! -s "$reference_file" ]]; then
                log_error_no_exit "Reference license is missing, unreadable, or empty: $reference_file"
                return 1
        fi

        # Read the reference into an array without newline delimiters. All other
        # characters, including trailing spaces and tabs, are initially preserved.
        if ! mapfile -t reference_lines < "$reference_file"; then
                log_error_no_exit "Unable to read reference license: $reference_file"
                return 1
        fi

        # Normalize permitted representation differences in the reference.
        for ((line_index = 0; line_index < ${#reference_lines[@]}; line_index++)); do
                normalize_license_line "${reference_lines[line_index]}"
                reference_lines[line_index]="$REPLY"
        done

        # Ignore only blank separator lines at the end of the reference. Internal
        # blank lines remain significant.
        while ((${#reference_lines[@]} > 0)); do
                last_index=$((${#reference_lines[@]} - 1))

                if [[ -z "${reference_lines[last_index]}" ]]; then
                        unset 'reference_lines[last_index]'
                else
                        break
                fi
        done

        reference_count=${#reference_lines[@]}

        if ((reference_count == 0)); then
                log_error_no_exit "Reference license contains no license text: $reference_file"
                return 1
        fi

        if ! exec {source_fd}< "$source_file"; then
                log_error_no_exit "Unable to open source file: $source_file"
                return 1
        fi

        # Consume an allowed shebang. If line one is not a shebang, reopen the
        # source so comparison begins at line one.
        if allow_shebang "$source_file"; then
                first_source_line=""

                if IFS= read -r first_source_line <&"$source_fd" ||
                        [[ -n "$first_source_line" ]]; then

                        normalize_license_line "$first_source_line"
                        first_source_line="$REPLY"

                        if [[ "$first_source_line" != '#!'* ]]; then
                                exec {source_fd}<&-

                                if ! exec {source_fd}< "$source_file"; then
                                        log_error_no_exit "Unable to reopen source file: $source_file"
                                        return 1
                                fi
                        fi
                else
                        exec {source_fd}<&-
                        return 1
                fi
        fi

        # Compare each meaningful reference line with exactly one source line.
        for ((line_index = 0; line_index < reference_count; line_index++)); do

                source_line=""

                # A final nonempty line without a newline is still compared. An empty
                # result means the source ended before the reference license.
                if ! IFS= read -r source_line <&"$source_fd"; then
                        if [[ -z "$source_line" ]]; then
                                log_warning "License header ended before reference line $((line_index + 1)): $source_file"
                                exec {source_fd}<&-
                                return 1
                        fi
                fi

                normalize_license_line "$source_line"
                source_line="$REPLY"
                expected_line="${reference_lines[line_index]}"

                if [[ "$source_line" != "$expected_line" ]]; then
                        printf -v expected_quoted '%q' "$expected_line"
                        printf -v actual_quoted '%q' "$source_line"

                        log_warning "License mismatch at license line $((line_index + 1)) in: $source_file"
                        log_warning "Expected: $expected_quoted"
                        log_warning "Actual:   $actual_quoted"

                        exec {source_fd}<&-
                        return 1
                fi
        done

        exec {source_fd}<&-
        return 0
}

# Determine whether a license header already starts at the required source
# location.
#
# This is only a duplicate-prevention guard. Complete validation remains the
# responsibility of line_reference_match().
license_header_has_started()
{
        local source_file="$1"
        local reference_file="$2"

        local reference_line=""
        local source_line=""
        local source_fd=""
        local -i found_reference_line=0

        if [[ ! -r "$source_file" || ! -r "$reference_file" || ! -s "$reference_file" ]]; then
                return 1
        fi

        # Find the first nonblank normalized line in the approved reference.
        while IFS= read -r reference_line || [[ -n "$reference_line" ]]; do

                normalize_license_line "$reference_line"
                reference_line="$REPLY"

                if [[ -n "$reference_line" ]]; then
                        found_reference_line=1
                        break
                fi
        done < "$reference_file"

        if ((found_reference_line == 0)); then
                return 1
        fi

        if ! exec {source_fd}< "$source_file"; then
                return 1
        fi

        source_line=""

        if ! IFS= read -r source_line <&"$source_fd" && [[ -z "$source_line" ]]; then
                exec {source_fd}<&-
                return 1
        fi

        normalize_license_line "$source_line"
        source_line="$REPLY"

        # If line one is an allowed shebang, compare the reference against the next
        # source line.
        if allow_shebang "$source_file" && [[ "$source_line" == '#!'* ]]; then

                source_line=""

                if ! IFS= read -r source_line <&"$source_fd" &&
                        [[ -z "$source_line" ]]; then
                        exec {source_fd}<&-
                        return 1
                fi

                normalize_license_line "$source_line"
                source_line="$REPLY"
        fi

        exec {source_fd}<&-

        [[ "$source_line" == "$reference_line" ]]
}

# Return zero if the file is ignored by the repository's normal Git ignore
# rules.
#
# Git automatically evaluates:
#   - Repository .gitignore files.
#   - Nested .gitignore files.
#   - .git/info/exclude.
#   - Configured global ignore rules.
#
# The --no-index option causes ignore matching to be evaluated even if a file
# is already tracked. This is useful for a filesystem-oriented compliance
# scan.
#
# Git check-ignore return values:
#   0: Ignored.
#   1: Not ignored.
#   Other: Operational error.
#
# Operational errors fail open for scanning, not open for compliance: the file
# is scanned rather than skipped.
is_ignored_by_repo_gitignore()
{
        local file_path="$1"
        local rel_path=""
        local git_status=0

        if [[ -z "${REPO_ROOT:-}" ]]; then
                return 1
        fi

        if ! git -C "$REPO_ROOT" rev-parse --is-inside-work-tree > /dev/null 2>&1; then
                return 1
        fi

        # Ignore rules are only meaningful for paths located within this
        # repository.
        if [[ "$file_path" != "$REPO_ROOT" &&
                "$file_path" != "$REPO_ROOT/"* ]]; then
                return 1
        fi

        if ! rel_path="$(realpath --relative-to="$REPO_ROOT" -- "$file_path")"; then
                log_warning "Could not calculate repository-relative path for: $file_path"
                return 1
        fi

        git -C "$REPO_ROOT" check-ignore -q --no-index -- "$rel_path"
        git_status=$?

        case "$git_status" in
                0)
                        return 0
                        ;;
                1)
                        return 1
                        ;;
                *)
                        # Do not skip the file when ignore evaluation fails. Scanning it
                        # is the safer behavior.
                        log_warning "Git ignore evaluation failed; file will be scanned: $file_path"
                        return 1
                        ;;
        esac
}

# Return zero if the supplied file should be skipped.
should_skip_file()
{
        local file_path="$1"

        if is_ignored_library_path "$file_path"; then
                log_info "Skipping excluded library file: $file_path"
                return 0
        fi

        if is_ignored_by_repo_gitignore "$file_path"; then
                log_info "Skipping Git-ignored file: $file_path"
                return 0
        fi

        return 1
}

# Insert the applicable reference-license header into a source file.
#
# The supplied offset controls where the license is inserted:
#   - Zero inserts the license at the beginning of the file.
#   - A nonzero offset inserts it immediately after a shebang.
#
# The replacement is created in the source file's directory so that the final
# mv is an atomic rename on the same filesystem.
#
# Return values:
#   0: The license was inserted successfully.
#   1: Validation, temporary-file creation, writing, or replacement failed.
install_license_header()
{
        local source_file="$1"
        local reference_file="$2"
        local offset="$3"

        local source_dir=""
        local source_name=""
        local temporary_file=""

        if [[ ! -f "$source_file" ]]; then
                log_error_no_exit "Cannot fix a non-regular file: $source_file"
                return 1
        fi

        if [[ ! -r "$source_file" ]]; then
                log_error_no_exit "Cannot read file while fixing license: $source_file"
                return 1
        fi

        if [[ ! -w "$source_file" ]]; then
                log_error_no_exit "Cannot write file while fixing license: $source_file"
                return 1
        fi

        if [[ ! -r "$reference_file" || ! -s "$reference_file" ]]; then
                log_error_no_exit "License reference is missing, unreadable, or empty: $reference_file"
                return 1
        fi

        if [[ ! "$offset" =~ ^[0-9]+$ ]]; then
                log_error_no_exit "Invalid insertion offset '$offset' for: $source_file"
                return 1
        fi

        # Reject an offset beyond the end of the source file.
        local source_size=""
        source_size="$(wc -c < "$source_file")"

        if [[ ! "$source_size" =~ ^[0-9]+$ ]] || ((offset > source_size)); then
                log_error_no_exit "License insertion offset is outside the file: $source_file"
                return 1
        fi

        source_dir="$(dirname -- "$source_file")"
        source_name="$(basename -- "$source_file")"

        # Create the temporary file beside the source file. This keeps the final
        # rename on the same filesystem.
        if ! temporary_file="$(mktemp -- "${source_dir}/.${source_name}.license.XXXXXX")"; then
                log_error_no_exit "Unable to create temporary file beside: $source_file"
                return 1
        fi

        # Construct:
        #   original bytes before offset
        #   + complete reference license
        #   + original bytes from offset onward
        #
        # For a shebang file, the bytes before offset contain exactly the first
        # line, including its line terminator.
        if ! {
                if ((offset > 0)); then
                        head -c "$offset" -- "$source_file"
                fi

                cat -- "$reference_file"
                tail -c "+$((offset + 1))" -- "$source_file"
        } > "$temporary_file"; then
                log_error_no_exit "Failed to construct licensed file: $source_file"
                rm -f -- "$temporary_file"
                return 1
        fi

        # Preserve the source file's permission bits. This is particularly
        # important for executable Shell and Python scripts.
        if ! chmod --reference="$source_file" -- "$temporary_file"; then
                log_error_no_exit "Unable to preserve file permissions while fixing: $source_file"
                rm -f -- "$temporary_file"
                return 1
        fi

        # Atomically replace the original file. The temporary file was created in
        # the same directory to avoid a cross-filesystem rename.
        if ! mv -f -- "$temporary_file" "$source_file"; then
                log_error_no_exit "Unable to replace source file after adding license: $source_file"
                rm -f -- "$temporary_file"
                return 1
        fi

        return 0
}

# Validate one file against its applicable reference-license header.
#
# In check mode:
#   - Missing or noncanonical licenses are reported as failures.
#
# In fix mode:
#   - A license is inserted only when it is genuinely absent.
#   - If a license appears to exist but differs from the reference, the
#     function fails rather than inserting a duplicate.
#
# Return values:
#   0: The license was present or installed successfully.
#   1: Validation failed, an existing header is noncanonical, or repair failed.
check_file_for_license()
{
        local file_path="$1"
        local reference_file=""
        local offset="0"
        local first_line=""

        if [[ ! -f "$file_path" ]]; then
                log_error_no_exit "Not a regular file: $file_path"
                return 1
        fi

        if [[ ! -r "$file_path" ]]; then
                log_error_no_exit "File is not readable: $file_path"
                return 1
        fi

        if ! reference_file="$(select_license_reference "$file_path")"; then
                log_error_no_exit "Unsupported file type: $file_path"
                return 1
        fi

        if [[ ! -r "$reference_file" || ! -s "$reference_file" ]]; then
                log_error_no_exit "Selected reference license is missing, unreadable, or empty: $reference_file"
                return 1
        fi

        # The complete approved license is already present. No modification is
        # required.
        if line_reference_match "$file_path" "$reference_file"; then
                if allow_shebang "$file_path"; then
                        first_line=""

                        if IFS= read -r first_line < "$file_path" || [[ -n "$first_line" ]]; then

                                first_line="${first_line%$'\r'}"

                                if [[ "$first_line" == '#!'* ]]; then
                                        log_success "License header found immediately after shebang: $file_path"
                                        return 0
                                fi
                        fi
                fi

                log_success "License header found: $file_path"
                return 0
        fi

        # The complete comparison failed. If the canonical license's first line is
        # already present at the expected location, this is an existing but
        # noncanonical license—not an absent license.
        #
        # Refuse to insert another copy. This is the critical idempotency guard.

        if ((FIX_MODE == 0)); then
                log_error_no_exit "The following file does not have the required license: $file_path"
                return 1
        fi

        if license_header_has_started "$file_path" "$reference_file"; then
                log_error_no_exit "An existing license header does not match the approved reference: $file_path"
                log_error_no_exit "Refusing to insert a duplicate license header"
                return 1
        fi

        # Determine the insertion position only after establishing that an existing
        # license does not already begin at the required location.
        if ! offset="$(offset_checker "$file_path")"; then
                log_error_no_exit "Could not determine the license insertion position for: $file_path"
                return 1
        fi

        if [[ ! "$offset" =~ ^[0-9]+$ ]]; then
                log_error_no_exit "Invalid license insertion offset '$offset' for: $file_path"
                return 1
        fi

        if ! install_license_header "$file_path" "$reference_file" "$offset"; then
                log_error_no_exit "Failed to install the required license: $file_path"
                return 1
        fi

        # Verify through the same line-based policy used for ordinary validation.
        if ! line_reference_match "$file_path" "$reference_file"; then
                log_error_no_exit "License installation verification failed: $file_path"
                return 1
        fi

        if ((offset > 0)); then
                log_success "[FIXED] License inserted immediately after shebang: $file_path"
        else
                log_success "[FIXED] License inserted at beginning of file: $file_path"
        fi

        return 0
}

# Scan either one explicit file or all supported files under a directory.
#
# The scan fails closed when:
#   - The target does not exist.
#   - A reference-license file is unavailable or empty.
#   - An explicitly supplied file is unsupported.
#   - No non-ignored files are scanned.
#   - Any source file fails validation.
scan_target()
{
        local requested_path="$1"
        local target_path=""
        local file_path=""
        local ignored_dir=""

        local -i scanned_count=0
        local -i skipped_count=0
        local -i failed_count=0
        local -i first_ignore=1

        local -a ignore_find_expr=()
        local -a find_depth_expr=()

        if [[ ! -e "$requested_path" ]]; then
                log_error_no_exit "Target path does not exist: $requested_path"
                return 1
        fi

        # Canonicalize the target so repository containment checks work correctly
        # for both relative and absolute command-line paths.
        if ! target_path="$(realpath -- "$requested_path")"; then
                log_error_no_exit "Unable to resolve target path: $requested_path"
                return 1
        fi

        # A directly targeted ignored directory, or a file under one, is intentionally
        # outside the license check's scope.
        if is_ignored_library_path "$target_path"; then
                log_info "Skipping excluded library target: $target_path"
                return 0
        fi

        if ! license_finder; then
                log_error_no_exit "License scan cannot continue without valid reference files"
                return 1
        fi

        log_info "Scanning target: $target_path"
        log_info "Scripting license reference: $SCRIPTING_LICENSE_FILE"
        log_info "C-style license reference: $C_STYLE_LICENSE_FILE"

        if [[ -n "${REPO_ROOT:-}" ]]; then
                log_info "Using Git ignore rules from repository: $REPO_ROOT"
        else
                log_warning "No Git repository detected; Git ignore rules will not be applied"
        fi

        # Handle an explicitly supplied regular file.
        if [[ -f "$target_path" ]]; then
                if should_skip_file "$target_path"; then
                        skipped_count+=1
                else
                        scanned_count+=1

                        # This must call the content-validation function. Calling only
                        # select_license_reference would incorrectly report success
                        # without inspecting the file.
                        if ! check_file_for_license "$target_path"; then
                                failed_count+=1
                        fi
                fi

                # Handle a directory recursively.
        elif [[ -d "$target_path" ]]; then
                # Construct:
                #
                #   \( -type d
                #      \( -iname rsccore -o -iname rsccomms -o -iname rscvepa \)
                #      -prune
                #   \) -o
                #
                # Pruning prevents find from descending into an excluded directory.
                ignore_find_expr=('(' -type d '(')
                first_ignore=1

                for ignored_dir in "${LIBRARY_IGNORE_LIST[@]}"; do
                        if ((first_ignore == 0)); then
                                ignore_find_expr+=(-o)
                        fi

                        ignore_find_expr+=(-iname "$ignored_dir")
                        first_ignore=0
                done

                ignore_find_expr+=(')' -prune ')' -o)

                while IFS= read -r -d '' file_path; do
                        if should_skip_file "$file_path"; then
                                skipped_count+=1
                                continue
                        fi

                        scanned_count+=1

                        if ! check_file_for_license "$file_path"; then
                                failed_count+=1
                        fi
                        if [[ -n "$MAX_DEPTH" ]]; then
                                find_depth_expr=(-maxdepth "$MAX_DEPTH")
                                log_info "Maximum scan depth: $MAX_DEPTH"
                        else
                                find_depth_expr=()
                                # log_info "Maximum scan depth: unbounded"
                        fi
                done < <(
                        find "$target_path" \
                                "${find_depth_expr[@]}" \
                                "${ignore_find_expr[@]}" \
                                -type f \
                                \( \
                                -name "*.c" -o \
                                -name "*.h" -o \
                                -name "*.cpp" -o \
                                -name "*.hpp" -o \
                                -name "*.rs" -o \
                                -name "*.cmake" -o \
                                -name "CMakeLists.txt" -o \
                                -name "*.sh" -o \
                                -name "*.gitlab-ci.yml" -o \
                                -name "*.py" \
                                \) \
                                -print0
                )
        else
                log_error_no_exit "Target is neither a regular file nor a directory: $target_path"
                return 1
        fi

        log_info "Scanned files: $scanned_count"
        log_info "Skipped files: $skipped_count"
        log_info "Failed files: $failed_count"

        # A compliance check that scanned nothing must not silently pass.
        if ((scanned_count == 0)); then
                log_error_no_exit "No matching non-ignored files were scanned in: $target_path"
                return 1
        fi

        if ((failed_count > 0)); then
                log_error_no_exit "License check failed. Files with missing or incorrect headers: $failed_count"
                return 1
        fi

        log_success "License check passed for all scanned files."
        return 0
}

# Initialize paths, load logging helpers, process arguments, and execute the
# license scan.
main()
{
        local detected_repo_root=""
        local parse_status=0

        # SCRIPT_DIR must be initialized before it is used to locate config.sh or
        # any license reference files.
        if ! SCRIPT_DIR="$(cd -- "$(dirname -- "$(realpath -- "$0")")" && pwd -P)"; then
                printf 'ERROR: Unable to determine script directory\n' >&2
                return 1
        fi

        # Initialize mutable command-line state before parsing arguments.
        FIX_MODE=0
        TARGET_PATH="$(pwd)"
        MAX_DEPTH=""

        # Load logging helpers exactly once.
        if [[ -f "$SCRIPT_DIR/config.sh" ]]; then
                # shellcheck source=SCRIPTDIR/config.sh
                source "$SCRIPT_DIR/config.sh"
        else
                printf '\033[31mERROR: Cannot find config.sh: %s\033[0m\n' "$SCRIPT_DIR/config.sh" >&2
                return 1
        fi

        # Prefer Git's authoritative repository root. If this script is outside a
        # work tree, ignore-rule handling will be disabled.
        # Needed if inside a container
        export GIT_DISCOVERY_ACROSS_FILESYSTEM=1
        if detected_repo_root="$(git -C "$SCRIPT_DIR" rev-parse --show-toplevel 2> /dev/null)"; then
                if ! REPO_ROOT="$(realpath -- "$detected_repo_root")"; then
                        log_error_no_exit "Unable to resolve Git repository root: $detected_repo_root"
                        return 1
                fi
        else
                REPO_ROOT=""
        fi

        # Define paths after SCRIPT_DIR has been initialized.
        SCRIPTING_LICENSE_FILE="$SCRIPT_DIR/../docs/references/scripting_license.txt"
        C_STYLE_LICENSE_FILE="$SCRIPT_DIR/../docs/references/c_style_license.txt"

        readonly SCRIPT_DIR
        readonly REPO_ROOT
        readonly SCRIPTING_LICENSE_FILE
        readonly C_STYLE_LICENSE_FILE

        parse_args "$@"
        parse_status=$?

        # Status two means that help was requested.
        if ((parse_status == 2)); then
                return 0
        fi

        if ((parse_status != 0)); then
                return 1
        fi

        if [[ -n "$REPO_ROOT" ]]; then
                log_info "Detected Git repository root: $REPO_ROOT"
        else
                log_warning "No Git repository detected; repository ignore rules are disabled"
        fi

        if ((FIX_MODE == 1)); then
                log_info "Mode: FIX"
        else
                log_info "Mode: CHECK"
        fi

        unset GIT_DISCOVERY_ACROSS_FILESYSTEM

        if ! scan_target "$TARGET_PATH"; then
                return 1
        fi

        return 0
}

# Explicitly propagate main's result to the shell or CI runner.
main "$@"
exit $?
