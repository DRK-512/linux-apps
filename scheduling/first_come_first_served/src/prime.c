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
#include "prime_functions.h"

// This is the child that is created from the main.c function
int main(int argc, char *argv[])
{

        // generate random number, and get the PID
        calculatedPrime = bigRandom();
        process_num     = (uint16_t)atoi(argv[1]);
        int numPrinted  = 0;
        pid             = getpid();

        // initalize the signal
        struct sigaction sa;
        memset(&sa, 0, sizeof(sa));
        sa.sa_handler = sigHandler;
        sigaction(SIGTSTP, &sa, NULL);
        sigaction(SIGCONT, &sa, NULL);
        sigaction(SIGTERM, &sa, NULL);

        printf("Process %d: I just got started and my PID is: %d\n", process_num, pid);
        printf("Process %d: I'll be finding the next prime number from: %d\n", process_num, calculatedPrime);
        u_int64_t numberToCheck = calculatedPrime + 1;

        // now we check if our number is prime
        while (numPrinted < 10)
        {
                if (checkPrimeAndPrint(numberToCheck) == 1)
                        numPrinted++;
                numberToCheck++;
        }
}
