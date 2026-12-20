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
cmake_minimum_required(VERSION 3.10)
project(fibonacci_module)

# Kernel module configuration
set(KERNEL_DIR /lib/modules/${CMAKE_SYSTEM_VERSION}/build)
set(MODULE_NAME fibonacci)

# Source files
set(FIBONACCI_SOURCES src/fibonacci.c)

# Generate a Makefile for kernel module building
file(
        WRITE ${CMAKE_CURRENT_BINARY_DIR}/Makefile
        "\
obj-m += fibonacci.o\n\
fibonacci-objs := src/fibonacci.o\n\
all:\n\tmake -C /lib/modules/$(shell uname -r)/build M=$(PWD) modules\n\
clean:\n\tmake -C /lib/modules/$(shell uname -r)/build M=$(PWD) clean\n"
)

# Build kernel module using the generated Makefile
add_custom_target(
        kernel_module_build
        COMMAND make -C /lib/modules/${CMAKE_SYSTEM_VERSION}/build M=${CMAKE_CURRENT_BINARY_DIR} modules
        WORKING_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}
)

# Installation target
add_custom_target(
        install_modules
        COMMAND sudo insmod ${MODULE_NAME}.ko
        DEPENDS kernel_module_build
)

# Upload target
add_custom_target(
        upload
        COMMAND sudo mknod /dev/fibonacci c 510 0
        COMMAND ls /dev/fibonacci
        DEPENDS install_modules
)

# Uninstallation target
add_custom_target(uninstall_modules COMMAND sudo rmmod ${MODULE_NAME})

# Reinstall target
add_custom_target(
        reinstall_modules
        COMMAND make -C ${KERNEL_DIR} M=${CMAKE_CURRENT_BINARY_DIR} clean
        COMMAND make -C ${KERNEL_DIR} M=${CMAKE_CURRENT_BINARY_DIR} modules
        COMMAND sudo rmmod ${MODULE_NAME}
        COMMAND sudo insmod ${MODULE_NAME}.ko
)

# Test executables
add_executable(test-with-gmp src/fibonacciCalc.c src/test-with-gmp.c)
target_link_libraries(test-with-gmp gmp)
target_include_directories(test-with-gmp PRIVATE include)

add_executable(test-without-gmp src/test-without-gmp.c)

# Clean target
add_custom_target(
        clean_all
        COMMAND make -C ${KERNEL_DIR} M=${CMAKE_CURRENT_BINARY_DIR} clean
        COMMAND rm -f test-without-gmp test-with-gmp
        DEPENDS uninstall_modules
)
