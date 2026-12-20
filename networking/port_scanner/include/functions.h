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
#ifndef FUNCTIONS_H
#define FUNCTIONS_H

#include <SFML/Network.hpp>
#include <cstdint>
#include <cstdlib>
#include <iomanip>
#include <iostream>
#include <optional>
#include <sstream>
#include <string>
#include <vector>

void helpFunction();
int  string_to_int(const std::string &string);

std::vector<int>         parse_ports_list(const std::string &list);
std::vector<std::string> split(const std::string &string, char delimiter = ' ', bool allow_empty = false);

// Template functions must be in the header file because the compiler must see it as a part of main.cpp
template <typename T> T maximum(const std::vector<T> &values)
{
        T max = values[0];
        for (T value : values)
        {
                if (value > max)
                        max = value;
        }
        return max;
}

template <typename T> size_t num_digits(T value)
{
        size_t count = (value < 0) ? 1 : 0;
        if (value == 0)
                return 0;
        while (value)
        {
                value /= 10;
                ++count;
        };
        return count;
}

template <typename T> std::vector<T> range(T min, T max)
{
        // If someone calls the function wrong, we fix it
        if (min > max)
        {
                T temp = min;
                min    = max;
                max    = temp;
        }
        if (min == max)
                return std::vector<T>(1, min);
        std::vector<T> values;
        for (; min <= max; ++min)
                values.push_back(min);
        return values;
}

#endif
