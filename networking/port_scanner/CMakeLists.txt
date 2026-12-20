###############################################################################
# MIT License
#
# Copyright (c) 2027 DRK-512
#
# Permission is hereby granted, free of charge, to any person obtaining a copy
# of this software and associated documentation files (the "Software"), to deal
# in the Software without restriction, including without limitation the rights
# to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
# copies of the Software, and to permit persons to whom the Software is
# furnished to do so, subject to the following conditions:
#
# The above copyright notice and this permission notice shall be included in all
# copies or substantial portions of the Software.
#
# THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
# IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
# FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
# AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
# LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
# OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
# SOFTWARE.
###############################################################################
cmake_minimum_required(VERSION 3.15)
set(PROJ_NAME port_scanner)
project(${PROJ_NAME})

add_executable(${PROJ_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/src/main.cpp ${CMAKE_CURRENT_SOURCE_DIR}/src/functions.cpp)

target_compile_options(
        ${PROJ_NAME}
        PRIVATE $<$<CXX_COMPILER_ID:GNU,Clang>:-Wall
                -Werror
                -Wextra
                -Wpedantic
                -Wshadow
                -Wformat
                -O2>
)

target_include_directories(${PROJ_NAME} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
set(SFML_STATIC_LIBRARIES ON)
find_package(
        SFML 3
        COMPONENTS Network System
        REQUIRED
)
target_link_libraries(${PROJ_NAME} PRIVATE SFML::Network SFML::System)

install(TARGETS ${PROJ_NAME} RUNTIME DESTINATION bin)
