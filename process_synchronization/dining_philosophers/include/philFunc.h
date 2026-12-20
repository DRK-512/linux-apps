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
#ifndef philFunc
#define philFunc

#include <pthread.h>
#include <semaphore.h>
#include <stdio.h>
#include <unistd.h>

#define maxPhil 5 // max number of philosophers
#define left (philNum + (maxPhil - 1)) % maxPhil
#define right (philNum + 1) % maxPhil
#define EAT_TIME 1     // Time it takes to eat
#define THINK_TIME 1   // Time it takes to think
#define allowedBites 3 // max amount of times philosophers are allowed to eat

enum philState
{
        think = 0,
        hung  = 1,
        eat   = 2
};

extern sem_t mutex;
extern sem_t philSem[maxPhil];

void *philosopher(void *num);

#endif
