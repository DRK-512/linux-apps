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
set(PROJ_NAME modified_cp)
project(${PROJ_NAME})

add_executable(${PROJ_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/src/main.c ${CMAKE_CURRENT_SOURCE_DIR}/src/functions.c)

target_include_directories(${PROJ_NAME} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)

add_compile_options(${PROJ_NAME} -Wall -Wextra -Wpedantic -Wshadow -Wformat)

install(TARGETS ${PROJ_NAME} RUNTIME DESTINATION bin)

# Unit Tests
find_path(
        UNITY_INCLUDE_DIR
        NAMES unity.h
        PATHS /usr/include/unity /usr/local/include/unity
)

find_library(
        UNITY_LIBRARY
        NAMES libunity.a
        PATHS /usr/lib /usr/local/lib
)

if (NOT UNITY_INCLUDE_DIR OR NOT UNITY_LIBRARY)
        message(FATAL_ERROR "Unity not found")
endif ()

add_executable(
        tests_functions ${CMAKE_CURRENT_SOURCE_DIR}/tests/unit_tests.c ${CMAKE_CURRENT_SOURCE_DIR}/src/functions.c
)

target_include_directories(tests_functions PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include ${UNITY_INCLUDE_DIR})

target_link_libraries(tests_functions PRIVATE ${UNITY_LIBRARY})

add_test(NAME functions_tests COMMAND tests_functions)
