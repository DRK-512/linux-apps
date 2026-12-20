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

# Directory names excluded from formatting and license checks.
readonly -a LIBRARY_IGNORE_LIST=(
        build
)

# For information on this script, look at the usage function below
usage()
{
        cat << EOF
Usage: $0 [OPTIONS] [PATH] [MAX_DEPTH]

Checks or automatically fixes formatting for:
  - CMake files (CMakeLists.txt, *.cmake)
  - Shell scripts (*.sh)
  - C/C++ source and headers
  - Rust (*.rs)
  - Python (*.py)
  - YML Files (.yml)

Options:
  -h, --help          Show this help message
  -f, --fix           Automatically apply formatting fixes (instead of just checking)

Arguments:
  PATH                File or directory to check/fix (default: ./)
  MAX_DEPTH           Maximum directory depth when scanning (only applies to directories)

Examples:
  $0                            # Check default location
  $0 --fix                      # Fix all files in default location
  $0 --fix ./scripts            # Fix everything in scripts/
  $0 ./scripts/my_script.sh     # Check single file
  $0 -f ./ 2                    # Fix with max depth of 2
EOF
}

parse_args()
{
        FIX_MODE=0
        local positional=()

        # Parse all arguments dynamically
        while [[ $# -gt 0 ]]; do
                case "$1" in
                        -h | --help)
                                usage
                                exit 0
                                ;;
                        -f | --fix)
                                FIX_MODE=1
                                shift
                                ;;
                        --)
                                shift
                                positional+=("$@")
                                break
                                ;;
                        -*)
                                usage
                                log_error "Unknown option: $1"
                                ;;
                        *)
                                positional+=("$1")
                                shift
                                ;;
                esac
        done

        # Reject unexpected extra arguments
        if ((${#positional[@]} > 2)); then
                usage
                log_error "Too many arguments (expected at most PATH and MAX_DEPTH)"
        fi

        local target_arg="${positional[0]:-}"
        local depth_arg="${positional[1]:-}"

        # First param = target we check (file or directory)
        if [[ -z "$target_arg" ]]; then
                SEARCH_TARGET="./"
                IS_FILE=0
        elif [[ -f "$target_arg" ]]; then
                SEARCH_TARGET="$target_arg"
                IS_FILE=1
                MAXDEPTH_ARGS=() # empty => unbounded recursion
                MAXDEPTH_DESC="N/A (Single File)"
        elif [[ -d "$target_arg" ]]; then
                SEARCH_TARGET="$target_arg"
                IS_FILE=0
        else
                usage
                log_error "Path does not exist: ${target_arg}"
        fi

        # Parse max depth (only applies if we are searching a directory)
        if [[ "$IS_FILE" -eq 0 ]]; then
                if [[ -z "$depth_arg" ]]; then
                        MAXDEPTH_ARGS=() # empty => unbounded recursion
                        MAXDEPTH_DESC="unbounded"
                elif [[ "$depth_arg" =~ ^[0-9]+$ ]]; then
                        if ((depth_arg < 1)); then
                                usage
                                log_error "Depth must be >= 1"
                        else
                                MAXDEPTH_ARGS=(-maxdepth "$depth_arg")
                                MAXDEPTH_DESC="$depth_arg"
                        fi
                else
                        usage
                        log_error "Invalid depth (must be a positive integer): ${depth_arg}"
                fi
        fi
}

# Returns zero when a path is located in an ignored directory.
path_is_ignored()
{
        local path=$1
        local normalized
        local ignored

        normalized=$(realpath -m -- "$path") || return 1
        normalized="${normalized,,}/"

        for ignored in "${LIBRARY_IGNORE_LIST[@]}"; do
                if [[ "$normalized" == *"/${ignored,,}/"* ]]; then
                        return 0
                fi
        done

        return 1
}

# Run the license checker against the same target selected for formatting.
#
# In normal mode, the license checker only validates files.
# In fix mode, --fix is passed so missing headers are inserted.
#
# Return values:
#   0: License validation or repair succeeded.
#   1: The checker was unavailable or license validation/repair failed.
run_license_check()
{
        local license_checker="${SCRIPT_DIR}/license_checker.sh"
        local license_command=()

        # Fail closed if the license checker cannot be found. Otherwise, formatting
        # could pass even though license validation never occurred.
        if [[ ! -f "$license_checker" ]]; then
                log_error_no_exit "License checker does not exist: ${license_checker}"
                FAIL_COUNT=$((FAIL_COUNT + 1))
                return 1
        fi

        if [[ ! -r "$license_checker" ]]; then
                log_error_no_exit "License checker is not readable: ${license_checker}"
                FAIL_COUNT=$((FAIL_COUNT + 1))
                return 1
        fi

        # Construct and invoke the license-checker command exactly once.
        license_command=(bash -- "$license_checker")

        if ((FIX_MODE == 1)); then
                license_command+=(--fix)
        fi

        license_command+=("$SEARCH_TARGET")

        if [[ "$IS_FILE" -eq 0 && ${#MAXDEPTH_ARGS[@]} -gt 0 ]]; then
                license_command+=("${MAXDEPTH_ARGS[1]}")
        fi

        if "${license_command[@]}"; then
                log_info "License check completed successfully: ${SEARCH_TARGET}"
                return 0
        fi

        # The license checker should print details for each failing file. Record one
        # aggregate failure here so the format checker ultimately exits nonzero.
        if [[ "$IS_FILE" -eq 1 ]]; then
                if ((FIX_MODE == 1)); then
                        log_error_no_exit "Failed to add or validate the license for: ${SEARCH_TARGET}"
                else
                        log_error_no_exit "The following file does not have the license: ${SEARCH_TARGET}"
                fi
        else
                if ((FIX_MODE == 1)); then
                        log_error_no_exit "One or more license headers could not be added or validated under: ${SEARCH_TARGET}"
                else
                        log_error_no_exit "One or more files do not have the required license under: ${SEARCH_TARGET}"
                fi
        fi

        FAIL_COUNT=$((FAIL_COUNT + 1))
        return 1
}

# Check we have all the format checking tools
check_tools()
{
        local tools=(cmake-format clang-format rustfmt shfmt autopep8 yamlfmt)
        for tool in "${tools[@]}"; do
                if ! command -v "$tool" > /dev/null 2>&1; then
                        log_error "Tool not found, related checks will fail: ${tool}"
                fi
        done
}

# ---- Generic file-format runner ----------------------------------------------
#
# Arguments:
#   $1     Human-readable label.
#   $2     Name of the indexed array containing the check command.
#   $3     Name of the indexed array containing the fix command.
#   $4...  One or more find-style filename patterns.
#
# Trust boundaries:
#   - Command arrays are trusted constants defined by this script.
#   - SEARCH_TARGET and discovered filenames may be attacker-controlled.
#   - Filename patterns are currently trusted constants from check_all.
#
# The filename is appended as exactly one command argument. It is never parsed
# as shell source.
run_check()
{
        local label
        local check_command_name
        local fix_command_name
        local selected_command_name
        local declaration
        local file
        local file_list
        local pat
        local basename

        local matched=0
        local snapshot=""
        local compare_status=0
        local ignored
        local first_ignore

        local -a ignore_expr=()
        local -a patterns=()
        local -a find_expr=()
        local -a files=()

        # Validate the generic runner's own interface.
        if (($# < 4)); then
                log_error_no_exit "run_check: expected LABEL CHECK_ARRAY FIX_ARRAY PATTERN..."
                FAIL_COUNT=$((FAIL_COUNT + 1))
                return 2
        fi

        label=$1
        check_command_name=$2
        fix_command_name=$3
        shift 3
        patterns=("$@")

        # Only permit ordinary shell variable names for nameref targets.
        # Current callers are trusted, but this prevents accidental array syntax
        # or malformed references from being introduced later.
        if [[ ! $check_command_name =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]] ||
                [[ ! $fix_command_name =~ ^[a-zA-Z_][a-zA-Z0-9_]*$ ]]; then
                log_error_no_exit "run_check: invalid command-array name for ${label}"
                FAIL_COUNT=$((FAIL_COUNT + 1))
                return 2
        fi

        # Require both command definitions to exist and to be indexed arrays.
        declaration=$(declare -p "$check_command_name" 2> /dev/null) ||
                {
                        log_error_no_exit "run_check: undefined check command array: ${check_command_name}"
                        FAIL_COUNT=$((FAIL_COUNT + 1))
                        return 2
                }

        if [[ $declaration != "declare -a "* && $declaration != "declare -ar "* ]]; then
                log_error_no_exit "run_check: ${check_command_name} is not an indexed array"
                FAIL_COUNT=$((FAIL_COUNT + 1))
                return 2
        fi

        declaration=$(declare -p "$fix_command_name" 2> /dev/null) ||
                {
                        log_error_no_exit "run_check: undefined fix command array: ${fix_command_name}"
                        FAIL_COUNT=$((FAIL_COUNT + 1))
                        return 2
                }

        if [[ $declaration != "declare -a "* && $declaration != "declare -ar "* ]]; then
                log_error_no_exit "run_check: ${fix_command_name} is not an indexed array"
                FAIL_COUNT=$((FAIL_COUNT + 1))
                return 2
        fi

        # Select an array by name
        # Bash namerefs preserve argument boundaries and don't parse array values or filenames as shell syntax.
        if ((FIX_MODE == 1)); then
                selected_command_name=$fix_command_name
        else
                selected_command_name=$check_command_name
        fi

        # using -n for name reference to another var (like a pointer)
        local -n selected_command=$selected_command_name

        if ((${#selected_command[@]} == 0)); then
                log_error_no_exit "run_check: selected command is empty for ${label}"
                FAIL_COUNT=$((FAIL_COUNT + 1))
                return 2
        fi

        if ((IS_FILE == 1)); then
                # Match only the final path component, equivalent to find -name.
                # The unquoted right-hand side deliberately acts as a glob pattern
                # inside [[ ]]. It is data for pattern matching, not shell source.
                basename=${SEARCH_TARGET##*/}

                for pat in "${patterns[@]}"; do
                        # We are intentional comparing globs NOTE: Both globs are trusted patterns
                        # shellcheck disable=SC2053
                        if [[ $basename == $pat ]]; then
                                matched=1
                                break
                        fi
                done

                # A single file that does not belong to this formatter is not an error.
                if ((matched == 0)); then
                        return 0
                fi

                files=("$SEARCH_TARGET")
        else
                # Construct:
                #   \( -name PATTERN1 -o -name PATTERN2 ... \)
                #
                # Each pattern remains one find argument even if it contains spaces,
                # wildcard characters, or other shell meta-characters.
                find_expr=('(')

                for pat in "${patterns[@]}"; do
                        if ((${#find_expr[@]} > 1)); then
                                find_expr+=(-o)
                        fi

                        find_expr+=(-name "$pat")
                done

                find_expr+=(')')

                # Use a temporary NUL-delimited list so find's status can be checked.
                # Process substitution would preserve filenames but would make the
                # producer's failure status difficult to retrieve reliably.
                file_list=$(mktemp "${TMPDIR:-/tmp}/format-check.XXXXXXXXXX") || {
                        log_error_no_exit "run_check: could not create temporary file for ${label}"
                        FAIL_COUNT=$((FAIL_COUNT + 1))
                        return 1
                }

                # Construct:
                #
                #   \( -type d \( -iname rsccore -o -iname rsccomms ... \) -prune \) -o
                #
                # This prevents find from entering an ignored directory or any of its
                # descendants.
                ignore_expr=('(' -type d '(')
                first_ignore=1

                for ignored in "${LIBRARY_IGNORE_LIST[@]}"; do
                        if ((first_ignore == 0)); then
                                ignore_expr+=(-o)
                        fi

                        ignore_expr+=(-iname "$ignored")
                        first_ignore=0
                done

                ignore_expr+=(')' -prune ')' -o)

                if ! find -- "$SEARCH_TARGET" \
                        "${MAXDEPTH_ARGS[@]}" \
                        "${ignore_expr[@]}" \
                        -type f \
                        "${find_expr[@]}" \
                        -print0 > "$file_list"; then

                        log_error_no_exit \
                                "run_check: file discovery failed for ${label}: ${SEARCH_TARGET}"
                        rm -f -- "$file_list"
                        FAIL_COUNT=$((FAIL_COUNT + 1))
                        return 1
                fi

                # Bash mapfile with a NUL delimiter safely supports spaces, newlines,
                # quotes, wildcard characters, and shell meta-characters in filenames.
                mapfile -d '' -t files < "$file_list"
                rm -f -- "$file_list"
        fi

        # Process every discovered file. In fix mode, preserve the original bytes
        # so we can distinguish an unchanged file from one modified by the formatter.
        for file in "${files[@]}"; do
                if ((FIX_MODE == 0)); then
                        # Check-only mode does not modify or snapshot the file.
                        if "${selected_command[@]}" "$file" > /dev/null 2>&1; then
                                log_info "[OK]    ${label}: ${file}"
                        else
                                log_error_no_exit "[FAIL]  ${label}: ${file}"
                                FAIL_COUNT=$((FAIL_COUNT + 1))
                        fi

                        continue
                fi

                # Create the snapshot outside the source tree so it cannot be discovered
                # and processed by another formatter invocation.
                snapshot=$(mktemp "${TMPDIR:-/tmp}/format-snapshot.XXXXXXXXXX") || {
                        log_error_no_exit "[FAIL]  ${label}: could not create snapshot for: ${file}"
                        FAIL_COUNT=$((FAIL_COUNT + 1))
                        continue
                }

                # Capture the exact original file contents before running the formatter.
                if ! cp -- "$file" "$snapshot"; then
                        log_error_no_exit "[FAIL]  ${label}: could not snapshot: ${file}"
                        rm -f -- "$snapshot"
                        FAIL_COUNT=$((FAIL_COUNT + 1))
                        continue
                fi

                # Run the formatter. The filename remains one opaque command argument.
                if ! "${selected_command[@]}" "$file" > /dev/null 2>&1; then
                        log_error_no_exit "[FAIL]  ${label}: formatter failed: ${file}"
                        rm -f -- "$snapshot"
                        FAIL_COUNT=$((FAIL_COUNT + 1))
                        continue
                fi

                # IMPORTANT: Keep cmp inside an if condition.
                #
                # cmp returns:
                #   0: files are identical
                #   1: files differ
                #   2 or greater: comparison error
                #
                # Running cmp as a standalone command can terminate the script when
                # errexit/set -e is enabled because "files differ" returns nonzero.
                if cmp -s -- "$snapshot" "$file"; then
                        log_info "[OK]    ${label}: ${file}"
                else
                        compare_status=$?

                        if ((compare_status == 1)); then
                                log_info "[FIXED] ${label}: ${file}"
                        else
                                log_error_no_exit \
                                        "[FAIL]  ${label}: could not compare original and formatted file: ${file}"
                                FAIL_COUNT=$((FAIL_COUNT + 1))
                        fi
                fi

                rm -f -- "$snapshot"
        done
}

# Define formatter commands as arrays and run each command against the
# applicable filename patterns.
check_all()
{
        local cfg_dir="${SCRIPT_DIR}/../ci/format_files"

        # I have to suppress the shellcheck SC2034 warning (which is just for unused parameters) because these
        # parameters are used for name reference calls instead of being actually called
        # If we write:
        # run_check "CMake" "$cmake_check" "$cmake_fix"
        # then $cmake_check and $cmake_fix expand only element zero of each array.
        # If we write:
        # run_check "CMake" "${cmake_check[@]}" "${cmake_fix[@]}"
        # all elements are preserved, but they become one flat sequence which run_check cannot determine where the
        # check command ends, where the fix command begins, and where the filename patterns begin.
        # So this is why I have to do it the way I did and ignore the unused warning call

        # CMake formatter commands
        # shellcheck disable=SC2034
        local -a cmake_check=(cmake-format -c "${cfg_dir}/cmake-format.yaml" --check)
        # shellcheck disable=SC2034
        local -a cmake_fix=(cmake-format -c "${cfg_dir}/cmake-format.yaml" -i)

        # Bash formatter commands
        # shellcheck disable=SC2034
        local -a bash_check=(shfmt -d)
        # shellcheck disable=SC2034
        local -a bash_fix=(shfmt -w)

        # C and C++ formatter commands
        # dry-run wont fail if there is an incorrect format, so we need Werror
        # shellcheck disable=SC2034
        local -a clang_check=(clang-format --dry-run --Werror "-style=file:${cfg_dir}/clang-format")
        # shellcheck disable=SC2034
        local -a clang_fix=(clang-format -i "-style=file:${cfg_dir}/clang-format")

        # Rust formatter commands
        # shellcheck disable=SC2034
        local -a rust_check=(rustfmt --check --config-path "${cfg_dir}/rustfmt.toml")
        # shellcheck disable=SC2034
        local -a rust_fix=(rustfmt --config-path "${cfg_dir}/rustfmt.toml")

        # Python check and fix commands
        # shellcheck disable=SC2034
        local -a python_check=(autopep8 --diff --exit-code)
        # shellcheck disable=SC2034
        local -a python_fix=(autopep8 --in-place)

        # Yaml file check (for gitlab-ci.yml files)
        # shellcheck disable=SC2034
        local -a yml_check=(yamlfmt -conf "${cfg_dir}/yamlfmt" -lint)
        # shellcheck disable=SC2034
        local -a yml_fix=(yamlfmt -conf "${cfg_dir}/yamlfmt")

        # ./run_check <Human-readable label> <Name of array with the check command> <fix flag call> <language line endings>
        # When using the local index lists above, we use name references, so we pass the string of the var instead of the actual var
        run_check "CMake" cmake_check cmake_fix "CMakeLists.txt" "*.cmake"
        run_check "Bash" bash_check bash_fix "*.sh"
        run_check "C/C++" clang_check clang_fix "*.c" "*.h" "*.cpp" "*.hpp"
        run_check "Rust" rust_check rust_fix "*.rs"
        run_check "Python" python_check python_fix "*.py"
        run_check "Gitlab-CI-YML" yml_check yml_fix "*.gitlab-ci.yml"
}

main()
{
        SEARCH_TARGET=""
        FAIL_COUNT=0
        MAXDEPTH_ARGS=()
        MAXDEPTH_DESC="unbounded"
        SCRIPT_DIR="$(cd -- "$(dirname -- "$(realpath -- "$0")")" && pwd)"

        # Define which constants are readonly
        readonly SCRIPT_DIR

        # Bring in the config.sh for logging
        if [[ -f "$SCRIPT_DIR/config.sh" ]]; then
                # shellcheck source=SCRIPTDIR/config.sh
                source "$SCRIPT_DIR/config.sh"
        else
                echo -e "\e[31mERROR: Cannot find config.sh\e[0m"
                exit 1
        fi

        parse_args "$@"

        # If the user directly targets an ignored directory or a file under one,
        # skip both formatting and license checks.
        if path_is_ignored "$SEARCH_TARGET"; then
                log_info "Skipping ignored path: ${SEARCH_TARGET}"
                exit 0
        fi

        if [[ "$IS_FILE" -eq 1 ]]; then
                log_info "Targeting single file: ${SEARCH_TARGET}"
        else
                log_info "Search dir: ${SEARCH_TARGET} (max depth ${MAXDEPTH_DESC})"
        fi

        if [[ "$FIX_MODE" -eq 1 ]]; then
                log_info "Mode: AUTO-FIX enabled"
        else
                log_info "Mode: DRY-RUN CHECK only"
        fi

        # First I check if the file has the license, and then I check its format
        run_license_check
        check_tools
        check_all

        # Now we display the results
        if ((FAIL_COUNT == 0)); then
                if [[ "$FIX_MODE" -eq 1 ]]; then
                        log_success "All files formatted successfully"
                else
                        log_success "All files in scope are correctly formatted"
                fi
                exit 0
        else
                if [[ "$FIX_MODE" -eq 1 ]]; then
                        log_warning "${FAIL_COUNT} file(s) encountered formatting tool errors"
                else
                        log_warning "${FAIL_COUNT} file(s) failed formatting checks"
                fi
                exit 1
        fi
}

main "$@"
