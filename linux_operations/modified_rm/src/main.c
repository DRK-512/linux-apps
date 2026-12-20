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
#include "functions.h"

int main(int argc, char *argv[])
{
        if (argc != 3)
        {
                printf("This program is meant to be a more secure way to rm "
                       "files\n");
                printf("This is done by finding out how much memory the file "
                       "takes up,\n");
                printf("Then overwritting it with random data, and only then "
                       "running the "
                       "remove function on it\n");
                printf("Usage: %s <filename> <passes>\n", argv[0]);
                return 1;
        }

        const char *filename = argv[1];
        int         passes   = atoi(argv[2]);

        if (passes <= 0)
        {
                printf("ERROR: Number of passes must be a positive integer\n");
                return 1;
        }

        // Make the rand seed based on current time so it is always different
        srand((unsigned)time(NULL));

        if (!secureDelete(filename, passes))
        {
                printf("File '%s' securely deleted with %d passes.\n", filename, passes);
        }
        else
        {
                printf("Failed to securely delete file '%s'\n", filename);
        }

        return 0;
}
