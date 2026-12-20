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

long getFileSize(FILE *file)
{
        fseek(file, 0L, SEEK_END);
        long size = ftell(file);
        fseek(file, 0L, SEEK_SET);
        return size;
}

// this overrites the file with random data
int overwriteFile(FILE *file, long size, int passes)
{
        unsigned char *randomData = malloc(size);
        if (randomData == NULL)
        {
                perror("ERROR: Failed to allocate memory for random data\n");
                return 1;
        }
        for (int pass = 0; pass < passes; pass++)
        {
                // Generate random data
                for (long i = 0; i < size; i++)
                {
                        randomData[i] = rand() % 256;
                }
                // Write random data to the file
                fwrite(randomData, 1, size, file);
                fflush(file);
                fseek(file, 0L,
                      SEEK_SET); // Reset the file position to the beginning for
                                 // the next pass
        }

        free(randomData);
        return 0;
}

// here we open the file, and overwrite it
int secureDelete(const char *filename, int passes)
{
        // Open the file in binary mode to ensure we have the exact data without
        // modifications
        FILE *file = fopen(filename, "rb+");
        if (file == NULL)
        {
                perror("ERROR: Failed to open file");
                return 1;
        }

        long size = getFileSize(file);

        // Overwrite the file with random data multiple times
        if (overwriteFile(file, size, passes))
        {
                return 1;
        }

        // close then delete the file
        fclose(file);
        if (remove(filename) != 0)
        {
                perror("ERROR: Failed to delete file");
                return 1;
        }

        return 0;
}
