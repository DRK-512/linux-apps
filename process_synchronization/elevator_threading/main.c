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
#include <pthread.h>
#include <semaphore.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

int main()
{
        /* Instead of making flags for these parameters, we instead do scanf
	 * The reason is because these parameters are required for every run
	 * and should be adjustable, and changed every run
	 */
        uint8_t num_people;
        uint8_t num_floors;
        uint8_t num_elevators;
        uint8_t waitTime;

        printf("\nHow many people are waiting? ");
        scanf("%hhd", &num_people);

        printf("How many floors does the building have? ");
        scanf("%hhd", &num_floors);

        printf("How long is everyone willing to wait? ");
        scanf("%hhd", &waitTime);

        pthread_t riderT[num_people];

        uint8_t i;
        for (i = 0; i < num_people; i++)
        {
                uint8_t *ID = malloc(sizeof(uint8_t));
                *ID         = i;
                //    pthread_create(&riderT[i], NULL, people, ID);
        }

        for (i = 0; i < num_people; i++)
        {
                //    pthread_join(riderT[i], NULL);
        }

        printf("Everyone has been sent to the floor they requested\n");
        printf("There are %d people, %d floors, and %d seconds", num_people, num_floors, waitTime);
        return 0;
}
