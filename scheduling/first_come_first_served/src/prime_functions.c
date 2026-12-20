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

pid_t    pid;
uint16_t process_num;
uint32_t calculatedPrime;

// This will check if a number is prime, then return it if it is
uint8_t checkPrimeAndPrint(uint32_t toCheck)
{
        uint32_t i     = 2;
        uint8_t  prime = 1;
        while (prime == 1 && i < toCheck / 2)
        {
                if (toCheck % i == 0)
                        prime = 0;
                i++;
        }
        return (prime);
}

// signal handler for child processes
void sigHandler(int signum)
{
        // first figure out which signal we are working with, then process it
        switch (signum)
        {
        case SIGTSTP:
                printf("Process %d: my PID is <%d>, and I am suspending\n", process_num, pid);
                printf("Process %d: The largest prime number I found was %u\n", process_num, calculatedPrime);
                pause();
                break;
        case SIGCONT:
                printf("Process %d: my PID is <%d>, and I am restarting\n", process_num, pid);
                printf("Process %d: The largest prime number I found was %u\n", process_num, calculatedPrime);
                break;
        case SIGTERM:
                printf("Process %d: my PID is <%d>, and I am terminating\n", process_num, pid);
                printf("Process %d: The largest prime number I found was %u\n", process_num, calculatedPrime);
                exit(EXIT_SUCCESS);
                break;
        default:
                break;
        }
}

uint32_t bigRandom()
{
        time_t   t;
        uint32_t n = 0;
        srand((unsigned)time(&t));
        while (n < 1000000000)
                n += rand();

        return n % 10000000000;
}
