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

int state[maxPhil];

sem_t mutex;
sem_t philSem[maxPhil];

// Checks if chopsticks are avaliable for the philospher to eat
void test(int philNum)
{
        if ((state[left] != eat) && (state[right] != eat) && (state[philNum] == hung))
        {

                state[philNum] = eat;
                sleep(EAT_TIME);

                sem_post(&philSem[philNum]);
                printf("Philosopher %d takes chopsticks %d and %d\n", philNum + 1, left + 1, philNum + 1);
                printf("Philosopher %d is now Eating\n", philNum + 1);
        }
}

void take_chopstick(int philNum)
{
        sem_wait(&mutex);

        // now that the philosopher is no longer thinking, they are now hungry
        state[philNum] = hung;

        printf("Philosopher %d is Hungry\n", philNum + 1);

        // check if we can eat
        test(philNum);

        sem_post(&mutex);

        // if we cant eat, wait until chopsticks are availble
        sem_wait(&philSem[philNum]);
}

void place_chopstick(int philNum)
{

        sem_wait(&mutex);

        // Now placing chopsticks to think
        state[philNum] = think;

        printf("Philosopher %d putting chopsticks %d and %d down\n", philNum + 1, left + 1, philNum + 1);
        printf("Philosopher %d is thinking\n", philNum + 1);

        // let left are right know chopsticks are availble
        test(left);
        test(right);

        sem_post(&mutex);
}

// This is the main thread for the philosophers
void *philosopher(void *num)
{
        int *i        = num;
        int  eatCount = 0; // you can always remove it and make it a while(1) for infitine eating
        while (eatCount < allowedBites)
        {
                // by default all philosophers are in the think state
                sleep(THINK_TIME);
                take_chopstick(*i);
                // Once we take the chopsticks we think about eating,
                // then in the place chopsticks function we actually eat
                sleep(THINK_TIME);
                place_chopstick(*i);
                eatCount++;
        }
        printf("Philosopher %d is no longer allowed to eat\n", *i + 1);
}
