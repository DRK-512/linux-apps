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
#include "philFunc.h"

/* 
 * Description: 
 * Basically we have a max of 5 philosophers who sit at a round table. 
 * There also is only one chopstick in between each philosopher, and each
 * philosopher needs 2 chopsticks in order to eat their food. So we
 * simualte this senario with the use of semaphores 
 * NOTE: All variables can be adjusted from the philFunc.h file
 */

int main()
{
        int       i;
        int       philArr[maxPhil] = {0, 1, 2, 3, 4};
        pthread_t thread_id[maxPhil];

        // create threads and initalize the mutex
        sem_init(&mutex, 0, 1);

        for (i = 0; i < maxPhil; i++)
        {
                sem_init(&philSem[i], 0, 0);
        }

        for (i = 0; i < maxPhil; i++)
        {
                // create philosopher processes
                pthread_create(&thread_id[i], NULL, philosopher, &philArr[i]);
                printf("Philosopher %d is thinking\n", i + 1);
        }

        for (i = 0; i < maxPhil; i++)
        {
                pthread_join(thread_id[i], NULL);
        }

        printf("All philosophers have stopped eating");
        return 0;
}
