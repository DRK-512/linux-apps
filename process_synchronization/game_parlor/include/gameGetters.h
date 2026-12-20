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
#ifndef gameGetters
#define gameGetters

#include <pthread.h>
#include <semaphore.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#define START_GAME 1
#define FINISH_GAME 2
#define maxDice 8
#define PLAY_TIME 1
#define NUM_ROUNDS 5

struct gameStruct
{
        char *name;
        char  numDice;
        char  round;
};

// Since we reference these in processing and in main we need them to be extern
extern int               available;
extern char              rounds[maxDice];
extern struct gameStruct games[maxDice];
extern sem_t             mutex, setupMutex, returnMutex;

char  getNumDice(char amount);
char *getName(char amount);
char *getRoundName(char amount);

#endif
