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

        options valid_options = {0, 0, 0, 0, 0};
        int     opt_return    = getopt(argc, argv, "p:stvc");

        /* sets argv to coresponding options */
        while (opt_return != -1)
        {
                switch (opt_return)
                {
                case 'c':
                        valid_options.cmdline = 1;
                        break;
                case 'p':
                        valid_options.pid = atoi(optarg);
                        break;
                case 's':
                        valid_options.state = 1;
                        break;
                case 't':
                        valid_options.program_time = 1;
                        break;
                case 'v':
                        valid_options.vmem = 1;
                        break;
                default:
                        show_options();
                        exit(EXIT_FAILURE);
                }
                opt_return = getopt(argc, argv, "p:stvc");
        }

        /* See if we have any options */
        if (!valid_options.pid && !valid_options.vmem && !valid_options.state && !valid_options.cmdline &&
            !valid_options.program_time)
        {
                show_options();
                exit(EXIT_FAILURE);
        }
        else if (!valid_options.pid)
        {
                /* PID should never be 0 since that is reserved */
                valid_options.pid = 1;
        }

        print_values(valid_options);
        return 0;
}
