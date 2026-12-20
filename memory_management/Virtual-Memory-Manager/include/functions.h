/******************************************************************************
* MIT License
* 
* Copyright (c) 2027 DRK-512
* 
* Permission is hereby granted, free of charge, to any person obtaining a copy
* of this software and associated documentation files (the "Software"), to deal
* in the Software without restriction, including without limitation the rights
* to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
* copies of the Software, and to permit persons to whom the Software is
* furnished to do so, subject to the following conditions:
* 
* The above copyright notice and this permission notice shall be included in all
* copies or substantial portions of the Software.
* 
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
* IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
* AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
* LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
* OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
* SOFTWARE.
******************************************************************************/
#ifndef functions
#define functions

#include <stdint.h> // For unit8
#include <stdio.h>
#include <stdlib.h>
#include <string.h> // for strcmp

// RAM is simulated by an array of 2^7 (128) bytes, or (16 * 8) bytes
uint16_t ram[8] = {0};

// Page size & frame size are 2^4 (16) bytes
// NOTE: page size is always equal to frame size, and must be compile time constant
#define page_size 16

// Number of pages in the process is 32 (512/16)
int page_table[32] = {0};

typedef struct
{
        const char *address_path;
        const char *process_path;
        int         help;
} arguments;

// Used to hold info needed for each page
typedef struct pages
{
        int  pageNumber;
        char values[page_size];
        int  notUsedCycles;
} pages;

arguments parse_args(int argc, char *argv[]);
uint8_t   check_args(arguments args);

void main_loop(const char *address_file, const char *process_file);

#endif
