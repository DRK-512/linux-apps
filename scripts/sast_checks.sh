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

# Purpose:
# Run the repository's C/C++ SAST policies against an existing CMake compilation
# database. The script does not configure or build anything.
#
# Reports are written beneath /tmp/sast_scan/ by default.
#
# Examples:
#   ./scripts/sast_checks.sh ./build
#   ./scripts/sast_checks.sh ./build --output ./sast-results

usage()
{
        local script_name="${0##*/}"

        cat << EOF_USAGE
Usage:
  ${script_name} <build-dir> [options]
  ${script_name} -h
  ${script_name} --help

Description:
  Runs clang-tidy policy checks and Infer against the compile_commands.json
  file in <build-dir>. This script does not configure or build anything.
  Directories named external or externals are excluded from analysis.

Arguments:
  <build-dir>      Existing CMake build directory containing
                   compile_commands.json.

Options:
  -h, --help       Display this help information and exit.

  -o, --output     Root directory for generated SAST reports.
                   The directory is created automatically when needed.
                   Default: /tmp/sast_scan/

Reports:
  Each invocation creates:

    <output-dir>/<build-dir-name>-<timestamp>/

  Generated files may include:

    sast_report.txt
    analyzer-status.tsv
    compile_commands.json
    misra-c-clang-tidy.log
    sast-c-clang-tidy.log
    misra-cpp-clang-tidy.log
    sast-cpp-clang-tidy.log
    infer.log
    infer-out/

Examples:
  ${script_name} ./build
  ${script_name} ./build -o ./sast-results
  ${script_name} --help
EOF_USAGE
}

parse_args()
{
        BUILD_DIR=""
        REPORT_ROOT="/tmp/sast_scan/"

        while [[ $# -gt 0 ]]; do
                case "$1" in
                        -h | --help)
                                if [[ -n "$BUILD_DIR" ]] || [[ $# -ne 1 ]]; then
                                        usage
                                        log_error_no_exit "${1} does not accept additional arguments"
                                        exit 2
                                fi

                                usage
                                exit 0
                                ;;

                        -o | --output)
                                if [[ $# -lt 2 ]] || [[ -z "$2" ]] || [[ "$2" == -* ]]; then
                                        log_error "${1} requires a directory path"
                                fi

                                REPORT_ROOT="$2"
                                shift 2
                                ;;

                        -o=* | --output=*)
                                REPORT_ROOT="${1#*=}"

                                if [[ -z "$REPORT_ROOT" ]]; then
                                        log_error "${1%%=*} requires a directory path"
                                fi

                                shift
                                ;;

                        -*)
                                log_error "Unknown option: ${1}"
                                ;;

                        *)
                                if [[ -z "$BUILD_DIR" ]]; then
                                        BUILD_DIR="$1"
                                else
                                        log_error "Unexpected positional argument: ${1}"
                                fi

                                shift
                                ;;
                esac
        done

        if [[ -z "$BUILD_DIR" ]]; then
                log_error_no_exit "A build directory is required"
                usage
                exit 2
        fi

        if [[ -e "$REPORT_ROOT" ]] && [[ ! -d "$REPORT_ROOT" ]]; then
                log_error "Report output path exists but is not a directory: ${REPORT_ROOT}"
        fi

        if [[ ! -d "$REPORT_ROOT" ]]; then
                log_info "Creating SAST report directory: ${REPORT_ROOT}"
                mkdir -p -- "$REPORT_ROOT" ||
                        log_error "Unable to create SAST report directory: ${REPORT_ROOT}"
        fi

        if [[ ! -w "$REPORT_ROOT" ]]; then
                log_error "SAST report directory is not writable: ${REPORT_ROOT}"
        fi

        REPORT_ROOT="$(realpath -- "$REPORT_ROOT")"

        readonly BUILD_DIR
        readonly REPORT_ROOT
}

init()
{
        SCRIPT_DIR="$(cd -- "$(dirname -- "$(realpath -- "$0")")" && pwd)"
        REPO_ROOT="$(realpath -- "${SCRIPT_DIR}/..")"

        readonly SCRIPT_DIR
        readonly REPO_ROOT

        if [[ -f "$SCRIPT_DIR/config.sh" ]]; then
                # shellcheck disable=SC1091
                source "$SCRIPT_DIR/config.sh"
        else
                echo -e "\e[31mERROR: Cannot find required file: ${SCRIPT_DIR}/config.sh\e[0m"
                exit 1
        fi

        parse_args "$@"

        if [[ ! -d "$BUILD_DIR" ]]; then
                log_error "Build directory does not exist: ${BUILD_DIR}"
        fi

        BUILD_DIR_RESOLVED="$(realpath -- "$BUILD_DIR")"
        COMPILE_DATABASE="${BUILD_DIR_RESOLVED}/compile_commands.json"

        # Name used in the report directory, sanitized for safe use in a path.
        REPORT_NAME="${BUILD_DIR_RESOLVED##*/}"
        REPORT_NAME="${REPORT_NAME//[^A-Za-z0-9._-]/_}"
        [[ -n "$REPORT_NAME" ]] || REPORT_NAME="build"

        readonly BUILD_DIR_RESOLVED
        readonly COMPILE_DATABASE
        readonly REPORT_NAME

        log_info "Build directory: ${BUILD_DIR_RESOLVED}"
        log_info "Report root: ${REPORT_ROOT}"
}

check_requirements()
{
        local tool

        if [[ ! -s "$COMPILE_DATABASE" ]]; then
                log_error "Compilation database is missing or empty: ${COMPILE_DATABASE}"
        fi

        for tool in jq run-clang-tidy infer tee; do
                if ! command -v "$tool" > /dev/null 2>&1; then
                        log_error "Required SAST tool was not found: ${tool}"
                fi
        done

        if ! jq -e 'type == "array" and length > 0' "$COMPILE_DATABASE" > /dev/null; then
                log_error "Compilation database is malformed or empty: ${COMPILE_DATABASE}"
        fi
}

record_analyzer_result()
{
        local label="$1"
        local status="$2"
        local finding_count="$3"
        local log_file="$4"

        printf '%s\t%s\t%s\t%s\n' \
                "$label" \
                "$status" \
                "$finding_count" \
                "$log_file" >> "$ANALYZER_STATUS_FILE"
}

count_clang_tidy_findings()
{
        local log_file="$1"
        local finding_count

        finding_count=$(grep -Ec ':[[:digit:]]+:[[:digit:]]+: (warning|error|fatal error):' \
                "$log_file" 2> /dev/null || true)

        printf '%s' "$finding_count"
}

run_tidy_policy()
{
        local label="$1"
        local config="$2"
        local file_regex="$3"
        local log_file="$4"
        local analyzer_status
        local finding_count

        if [[ ! -s "$config" ]]; then
                log_error_no_exit "Static-analysis policy is missing or empty: ${config}"
                record_analyzer_result "$label" 2 0 "$log_file"
                return 2
        fi

        log_info "Running ${label}"

        (
                set -o pipefail
                run-clang-tidy \
                        -p "$REPORT_DIRECTORY" \
                        -quiet \
                        -config-file="$config" \
                        "$file_regex" 2>&1 | tee "$log_file"
                exit "${PIPESTATUS[0]}"
        )

        analyzer_status=$?
        finding_count=$(count_clang_tidy_findings "$log_file")
        record_analyzer_result "$label" "$analyzer_status" "$finding_count" "$log_file"

        if [[ $analyzer_status -ne 0 ]]; then
                log_error_no_exit "${label} failed with exit status ${analyzer_status}"
                return "$analyzer_status"
        fi

        log_info "${label} completed with ${finding_count} reported diagnostic(s)"
        return 0
}

run_infer()
{
        local infer_log="${REPORT_DIRECTORY}/infer.log"
        local infer_tmp="${REPORT_DIRECTORY}/infer-tmp"
        local analyzer_status
        local finding_count=0

        log_info "Running Infer against the filtered compilation database"

        rm -rf -- "$INFER_RESULTS" "$infer_tmp"

        mkdir -p -- "$infer_tmp" ||
                log_error "Unable to create Infer temporary directory: ${infer_tmp}"

        chmod 700 "$infer_tmp"

        # TMPDIR keeps Infer's temporary argument files inside this scan's report
        # directory instead of allowing them to accumulate directly under /tmp.
        if TMPDIR="$infer_tmp" infer run \
                --results-dir "$INFER_RESULTS" \
                --compilation-database "$FILTERED_DATABASE" \
                > "$infer_log" 2>&1; then
                analyzer_status=0
        else
                analyzer_status=$?
        fi

        cat "$infer_log" || true

        if [[ -f "${INFER_RESULTS}/report.json" ]]; then
                finding_count=$(
                        jq 'length' "${INFER_RESULTS}/report.json" \
                                2> /dev/null ||
                                printf '0'
                )
        fi

        record_analyzer_result \
                "Infer" \
                "$analyzer_status" \
                "$finding_count" \
                "$infer_log"

        if [[ ! -d "$INFER_RESULTS" ]]; then
                log_error_no_exit \
                        "Infer did not create its result directory: ${INFER_RESULTS}"

                log_error_no_exit \
                        "Review the Infer log: ${infer_log}"

                return 2
        fi

        if [[ $analyzer_status -ne 0 ]]; then
                log_error_no_exit \
                        "Infer failed with exit status ${analyzer_status}"

                if [[ -f "${INFER_RESULTS}/toplevel.log" ]]; then
                        log_error_no_exit \
                                "Review the Infer log: ${INFER_RESULTS}/toplevel.log"
                else
                        log_error_no_exit \
                                "Review the Infer log: ${infer_log}"
                fi

                return "$analyzer_status"
        fi

        # Remove temporary argument files after successful analysis.
        rm -rf -- "$infer_tmp"

        log_info "Infer completed with ${finding_count} reported issue(s)"
        return 0
}

generate_sast_report()
{
        local overall_status="$1"
        local total_translation_units
        local c_translation_units
        local cpp_translation_units
        local total_findings
        local failed_analyzers

        total_translation_units=$(jq 'length' "$FILTERED_DATABASE")
        c_translation_units=$(jq '[.[] | select(.file | test("\\.c$"; "i"))] | length' \
                "$FILTERED_DATABASE")
        cpp_translation_units=$(jq \
                '[.[] | select(.file | test("\\.(cc|cp|cpp|cxx|c\\+\\+)$"; "i"))] | length' \
                "$FILTERED_DATABASE")

        total_findings=$(awk -F '\t' 'NR > 1 { total += $3 } END { print total + 0 }' \
                "$ANALYZER_STATUS_FILE")
        failed_analyzers=$(awk -F '\t' 'NR > 1 && $2 != 0 { failed += 1 } END { print failed + 0 }' \
                "$ANALYZER_STATUS_FILE")

        {
                echo "SAST Report"
                echo "==================="
                echo "Generated: $(date --iso-8601=seconds)"
                echo "Overall execution status: ${overall_status}"
                echo "Build directory: ${BUILD_DIR_RESOLVED}"
                echo "Compilation database: ${COMPILE_DATABASE}"
                echo "Filtered compilation database: ${FILTERED_DATABASE}"
                echo
                echo "Analysis Scope"
                echo "--------------"
                echo "Total translation units: ${total_translation_units}"
                echo "C translation units: ${c_translation_units}"
                echo "C++ translation units: ${cpp_translation_units}"
                echo "Directories named external or externals are excluded."
                echo
                echo "Analyzer Summary"
                echo "----------------"
                echo "Analyzer invocations with nonzero status: ${failed_analyzers}"
                echo "Total reported diagnostics/issues: ${total_findings}"
                echo
                printf '%-42s %-10s %-10s %s\n' "Analyzer" "Exit" "Findings" "Log"
                printf '%-42s %-10s %-10s %s\n' "--------" "----" "--------" "---"

                while IFS=$'\t' read -r label status findings log_file; do
                        [[ "$label" == "Analyzer" ]] && continue
                        printf '%-42s %-10s %-10s %s\n' \
                                "$label" "$status" "$findings" "$log_file"
                done < "$ANALYZER_STATUS_FILE"

                echo
                echo "Result Interpretation"
                echo "---------------------"
                echo "A nonzero analyzer exit status causes this script to fail."
                echo "Reported findings are counted and retained in analyzer logs, but the"
                echo "individual analyzer policy determines whether findings produce a"
                echo "nonzero exit status."
        } > "$SAST_REPORT"

        chmod 600 "$SAST_REPORT" "$ANALYZER_STATUS_FILE"

        log_info "Generated SAST report: ${SAST_REPORT}"
}

run_sast_scan()
{
        local report_timestamp
        local has_c=false
        local has_cpp=false
        local failure_count=0
        local overall_status="PASS"

        report_timestamp=$(date '+%Y%m%d-%H%M%S')
        REPORT_DIRECTORY="${REPORT_ROOT}/${REPORT_NAME}-${report_timestamp}"
        FILTERED_DATABASE="${REPORT_DIRECTORY}/compile_commands.json"
        INFER_RESULTS="${REPORT_DIRECTORY}/infer-out"
        ANALYZER_STATUS_FILE="${REPORT_DIRECTORY}/analyzer-status.tsv"
        SAST_REPORT="${REPORT_DIRECTORY}/sast_report.txt"

        readonly REPORT_DIRECTORY
        readonly FILTERED_DATABASE
        readonly INFER_RESULTS
        readonly ANALYZER_STATUS_FILE
        readonly SAST_REPORT

        mkdir -p -- "$REPORT_DIRECTORY" ||
                log_error "Unable to create SAST report directory: ${REPORT_DIRECTORY}"
        chmod 700 "$REPORT_DIRECTORY"

        printf 'Analyzer\tExitStatus\tFindings\tLogFile\n' > "$ANALYZER_STATUS_FILE"

        # Exclude third-party trees whose path contains a directory named
        # external or externals.
        jq '
        [
            .[]
            | select((.file | test("/(external|externals)/")) | not)
        ]
    ' "$COMPILE_DATABASE" > "$FILTERED_DATABASE" ||
                log_error "Unable to create filtered compilation database"

        if ! jq -e 'type == "array" and length > 0' "$FILTERED_DATABASE" > /dev/null; then
                log_error "No translation units remain after filtering: ${COMPILE_DATABASE}"
        fi

        if jq -e 'any(.[]; .file | test("\\.c$"; "i"))' \
                "$FILTERED_DATABASE" > /dev/null; then
                has_c=true
        fi

        if jq -e 'any(.[]; .file | test("\\.(cc|cp|cpp|cxx|c\\+\\+)$"; "i"))' \
                "$FILTERED_DATABASE" > /dev/null; then
                has_cpp=true
        fi

        log_info "SAST report directory: ${REPORT_DIRECTORY}"
        log_info "Filtered compilation database: ${FILTERED_DATABASE}"

        if [[ "$has_c" == true ]]; then
                run_tidy_policy \
                        "MISRA-C-oriented clang-tidy checks" \
                        "${REPO_ROOT}/ci/clang_tidy/misra_c.clang-tidy" \
                        '.*\.[cC]$' \
                        "${REPORT_DIRECTORY}/misra-c-clang-tidy.log" ||
                        failure_count=$((failure_count + 1))

                run_tidy_policy \
                        "C static-analysis checks" \
                        "${REPO_ROOT}/ci/clang_tidy/c_static_analysis.clang-tidy" \
                        '.*\.[cC]$' \
                        "${REPORT_DIRECTORY}/sast-c-clang-tidy.log" ||
                        failure_count=$((failure_count + 1))
        else
                log_warning "No C translation units found; skipping C clang-tidy policies"
        fi

        if [[ "$has_cpp" == true ]]; then
                run_tidy_policy \
                        "MISRA-C++-oriented clang-tidy checks" \
                        "${REPO_ROOT}/ci/clang_tidy/misra_cpp.clang-tidy" \
                        '.*\.(cc|cp|cpp|cxx|c\+\+)$' \
                        "${REPORT_DIRECTORY}/misra-cpp-clang-tidy.log" ||
                        failure_count=$((failure_count + 1))

                run_tidy_policy \
                        "C++ static-analysis checks" \
                        "${REPO_ROOT}/ci/clang_tidy/cpp_static_analysis.clang-tidy" \
                        '.*\.(cc|cp|cpp|cxx|c\+\+)$' \
                        "${REPORT_DIRECTORY}/sast-cpp-clang-tidy.log" ||
                        failure_count=$((failure_count + 1))
        else
                log_warning "No C++ translation units found; skipping C++ clang-tidy policies"
        fi

        run_infer || failure_count=$((failure_count + 1))

        if [[ $failure_count -ne 0 ]]; then
                overall_status="FAIL"
        fi

        generate_sast_report "$overall_status"

        if [[ $failure_count -ne 0 ]]; then
                log_error_no_exit "SAST failed: ${failure_count} analyzer invocation(s) failed"
                log_error_no_exit "Review the SAST report: ${SAST_REPORT}"
                return 1
        fi

        log_success "Static analysis completed successfully for ${BUILD_DIR_RESOLVED}"
        log_info "Review the SAST report: ${SAST_REPORT}"
        return 0
}

main()
{
        init "$@"
        check_requirements

        run_sast_scan || log_error "SAST checks failed for build directory: ${BUILD_DIR_RESOLVED}"
}

main "$@"
