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
#include "scheduler_functions.h"

int main(int argc, char *argv[])
{
        struct sigaction sa;
        struct itimerval timer;

        FILE *in_file = fopen(argv[1], "r");

        if (in_file == NULL)
        {
                printf("Error! Could not open file\n");
                exit(EXIT_FAILURE);
        }
        else
        {
                createData(in_file);
        }

        // start timer at 1 second, don't want start time at 0
        timer.it_value.tv_sec  = 1;
        timer.it_value.tv_usec = 0;

        // increament the timer by 1 sec
        timer.it_interval.tv_sec  = 1;
        timer.it_interval.tv_usec = 0;

        setitimer(ITIMER_REAL, &timer, NULL);

        // setup the signal to be handled
        memset(&sa, 0, sizeof(sa));
        sa.sa_handler = &scheduleHandler;
        sigaction(SIGALRM, &sa, NULL);

        while (1)
                ;
}
