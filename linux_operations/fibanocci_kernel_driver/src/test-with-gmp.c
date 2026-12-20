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
#include "fibonacciCalc.h"
#include <stdio.h>

/*
 * If you think this is not correct
 * reference up to 500: https://planetmath.org/listoffibonaccinumbers
 */
int main(int argc, int **argv)
{
        printf("Enter Fibonacci number you want: ");
        int number;

        if (scanf("%d", &number))
        {
                // Overloading would be very nice right now
                if (number > 93)
                {

                        mpz_t result; // [1] so technically * already
                        printf("Calculating Fibonacci Number for %d ... \n", number);
                        fibonacciCalcHigh(result, number);
                        gmp_printf("Fibonacci Number of %d is: %Zd\n", number, result);
                        printf("The # digits is: %d", countDigitsHigh(result));
                }
                else
                {
                        long long unsigned result;
                        printf("Fibonacci Number of %d: ", number);
                        fibonacciCalcLow(&result, number);
                        printf("%llu\n", result);
                        int length = countDigitsLow(result);
                        printf("The # digits is: %d", length);
                }
        }
        else
        {
                printf("Invalid input. Please enter a number below 93 .\n");
        }
        return 0;
}
