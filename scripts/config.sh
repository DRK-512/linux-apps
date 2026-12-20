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

# ERR Trap inherited by functions, exit on error, error on undefined vars, and pipe fails if any stage does
set -Eeuo pipefail
# Ensure IFS does not split on spaces (reduces code injection issues from whitespace in file names)
IFS=$'\n\t'

# Utilized for make
NUM_CPU="-j$(lscpu | grep "CPU(s):" | head -n1 | awk '{print $2}')"

export NUM_CPU
readonly NUM_CPU
readonly ERR="\e[31m"
readonly SUC="\e[32m"
readonly WARN="\e[33m"
readonly INFO="\e[36m"
readonly NC="\e[0m"

# Logging functions
log_error()
{
        echo -e "${ERR}[ERROR]${NC} $1"
        exit 1
}

log_error_no_exit()
{
        echo -e "${ERR}[ERROR]${NC} $1"
}

log_success()
{
        echo -e "${SUC}[SUCCESS]${NC} $1"
}

log_warning()
{
        echo -e "${WARN}[WARN]${NC} $1"
}

log_info()
{
        echo -e "${INFO}[INFO]${NC} $1"
}
