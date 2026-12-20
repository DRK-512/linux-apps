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
#ifndef functions
#define functions

#include <getopt.h>      // getopt | long_options | required_argumnents
#include <openssl/aes.h> // AES_BLOCK_SIZE
#include <openssl/evp.h> // EVP_CIPHER_CTX
#include <stdio.h>
#include <stdlib.h>  // malloc | EXIT_FAILURE
#include <string.h>  // strlen | strstr
#include <sys/shm.h> // shmget | shmat
#include <unistd.h>  // key_t

int initVals(int argc, char *argv[], key_t *m_key, unsigned char *m_aeskey);
int readMem(EVP_CIPHER_CTX *m_ctx, char *m_stash, unsigned char *m_aeskey);
int writeMem(EVP_CIPHER_CTX *m_ctx, char *m_stash, unsigned char *m_aeskey);

#endif