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

void helpFunction()
{
        std::cout << "This function is used to scan ports from a given IP\n";
        std::cout << " -i, --ip-address   input the IP addresses you are looking for\n";
        std::cout << "                    Examples: \n";
        std::cout << "                              -i 127.0.0.1 will search IP 127.0.0.1\n";
        std::cout << "                              -i localhost will search the IP 127.0.0.1\n";
        std::cout << "                                 default IP is localhost\n";

        std::cout << "\n -p, --port       input the ports you are scanning";
        std::cout << "\n                  Examples: ";
        std::cout << "\n                            -p 80 will scan port 80";
        std::cout << "\n                            -p 0-65535 will scan ports 0-65535";
        std::cout << "\n                               default ports to scan are 0-65535\n";

        std::cout << "\n -s, --show       display ports that are closed as well as open\n";

        std::cout << "\n -h, --help       display this help and exit\n";
}

int string_to_int(const std::string &string)
{
        std::stringstream sstream(string);
        int               i;
        sstream >> i;
        return i;
}

std::vector<std::string> split(const std::string &string, char delimiter, bool allow_empty)
{
        std::string              token;
        std::vector<std::string> tokens;
        std::stringstream        sstream(string);

        while (std::getline(sstream, token, delimiter))
        {
                if (allow_empty || token.size() > 0)
                        tokens.push_back(token);
        }
        return tokens;
}

std::vector<int> parse_ports_list(const std::string &list)
{
        std::vector<int> ports;
        for (const std::string &token : split(list, ','))
        {
                std::vector<std::string> strrange = split(token, '-');
                switch (strrange.size())
                {
                case 0:
                        ports.push_back(string_to_int(token));
                        break;
                case 1:
                        ports.push_back(string_to_int(strrange[0]));
                        break;
                case 2:
                {
                        int min = string_to_int(strrange[0]), max = string_to_int(strrange[1]);
                        for (int port : range(min, max))
                                ports.push_back(port);
                        break;
                }
                default:
                        break;
                }
        }
        return ports;
}
