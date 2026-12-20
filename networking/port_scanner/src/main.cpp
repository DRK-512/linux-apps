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

int main(int argc, char *argv[])
{
        std::string      address;
        std::vector<int> ports;
        bool             showClosed = false;

        /* Parse args really should be its own function, but whatever */
        if (argc >= 2)
        { /* switch statements don't support strings in C++, so that is why I used this */
                for (uint8_t i = 0; i < argc; i++)
                {
                        if ((std::string(argv[i]) == "-i") || (std::string(argv[i]) == "--ip-address"))
                                address = argv[i + 1];
                        else if ((std::string(argv[i]) == "-p") || (std::string(argv[i]) == "--port"))
                                /* here we convert the ports input into the correct format needed */
                                ports = parse_ports_list(std::string(argv[i + 1]));
                        else if ((std::string(argv[i]) == "-s") || (std::string(argv[i]) == "--show"))
                                showClosed = true;
                        else if ((std::string(argv[i]) == "-h") || (std::string(argv[i]) == "--help"))
                        {
                                helpFunction();
                                return 0;
                        }
                }
        }

        /* fill in defualt values if needed */
        if (address == "")
                address = "127.0.0.1";
        if (ports == parse_ports_list(""))
                ports = parse_ports_list("0-65535");

        /* scan ports with respect to the address given */
        std::cout << "Showing open ports on " << address << "...\n";

        /* this formats the number of spaces needed for the ports */
        size_t width = num_digits(maximum(ports));

        // Resolve once, outside the loop — DNS/parse only needs to happen one time.
        // For SFMLv2 we did not need this, but SFMLv3 is more strict and requires this check
        //const std::optional<std::vector<sf::IpAddress>> resolved = sf::Dns::resolve(address);
        const std::optional<sf::IpAddress> resolved = sf::IpAddress::resolve(address);
        if (!resolved)
        {
                std::cerr << "Error: could not resolve address '" << address << "'\n";
                return 1;
        }

        // Use the first resolved address.
        const sf::IpAddress remote = *resolved;

        for (int port : ports)
        {
                if (showClosed)
                {
                        /* This will check if the socket is open or not */
                        if (sf::TcpSocket().connect(remote, static_cast<unsigned short>(port)) ==
                            sf::Socket::Status::Done)
                                std::cout << "Port " << std::setw(width) << port << " : OPEN\n";
                        else
                                std::cout << "Port " << std::setw(width) << port << " : CLOSED\n";
                }
                else
                {
                        if (sf::TcpSocket().connect(remote, static_cast<unsigned short>(port)) ==
                            sf::Socket::Status::Done)
                                std::cout << "Port " << std::setw(width) << port << " : OPEN\n";
                }
        }
        std::cout << std::flush;
        return 0;
}
