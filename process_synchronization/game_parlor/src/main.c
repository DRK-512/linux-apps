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
#include "gameGetters.h"
#include "gameProcessing.h"
/* 
 * The program is intended to simulate a game parlor with the use of threads  
 * and semaphores people go up to the game parlor to borrow a number of dice for 
 * for their game each game has a different number of dice, and so we have to 
 * keep track of the dice so we know if a game can be played at that time or not
 */

int main()
{
        char      i, j; // switch this to a uint8
        pthread_t game_threads[maxDice];

        sem_init(&mutex, 0, 1);
        sem_init(&setupMutex, 0, 1);
        sem_init(&returnMutex, 0, 1);
        for (j = 0; j < NUM_ROUNDS; j++)
        {
                for (i = 0; i < maxDice; i++)
                {
                        // pass in the ID of the game
                        char *id = malloc(sizeof(char));
                        *id      = i;
                        pthread_create(&game_threads[i], NULL, game, id);
                }
                for (i = 0; i < maxDice; i++)
                {
                        pthread_join(game_threads[i], NULL);
                }
        }
        printf("\nAll games have completed their %d rounds!\nThanks for playing!\n", NUM_ROUNDS);
        return 0;
}
