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
set(PROJ_NAME shortest_runtime_scheduler)
project(${PROJ_NAME})

if (NOT CMAKE_BUILD_TYPE)
        set(default_build_type "Debug")
        message(STATUS "Set the build type to `${default_build_type}` as none was specified.")
        set(CMAKE_BUILD_TYPE
            ${default_build_type}
            CACHE STRING "Chooce the build type." FORCE
        )
        set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS "Debug" "Release" "MinSizeRel" "RelWithDebInfo")
endif ()
message(STATUS "myProject Build Type: ${CMAKE_BUILD_TYPE}")

add_executable(
        prime_${PROJ_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/src/prime.c ${CMAKE_CURRENT_SOURCE_DIR}/src/prime_functions.c
)
add_executable(
        ${PROJ_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/src/scheduler_functions.c ${CMAKE_CURRENT_SOURCE_DIR}/src/main.c
)
target_include_directories(prime_${PROJ_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_include_directories(${PROJ_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)

file(COPY ${CMAKE_CURRENT_SOURCE_DIR}/config/processes.txt DESTINATION ${CMAKE_CURRENT_BINARY_DIR})
