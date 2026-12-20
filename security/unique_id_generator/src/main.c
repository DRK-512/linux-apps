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
        char *cryptID;
        int   idSize = 32;

        initParams(argc, argv, &idSize);

        if (assignID(&cryptID))
        {
                exit(EXIT_FAILURE);
        }

        printf("String used to encrypt: %s\n", cryptID);

        srand(createSeedFromID(cryptID));
        printf("Randomly Generated Clear-Text ID: ");
        // Now I use the random seed to generate random numbers and capital/lower-case letters
        int i = 0, randomNum = 0;
        while (i < idSize)
        {
                randomNum = rand();
                // I want numbers and letters from ASCII table
                randomNum = 33 + randomNum % (122 - 48 + 1);
                if ((randomNum > 47 && randomNum < 58) || (randomNum > 64 && randomNum < 91) ||
                    (randomNum > 96 && randomNum < 123))
                {

                        if (i % 4 == 0 && i > 1)
                        {
                                printf("-");
                        }
                        printf("%c", randomNum);
                        i++;
                }
        }
        free(cryptID);
        return 0;
}
