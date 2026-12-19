cmake_minimum_required(VERSION 3.15)
set(PROJ_NAME id_generator)
project(${PROJ_NAME})

set(CMAKE_C_FLAGS "-Wall -Wextra -Werror")

add_executable(${PROJ_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/src/functions.c ${CMAKE_CURRENT_SOURCE_DIR}/src/main.c)
target_include_directories(${PROJ_NAME} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
# Need the math library
target_link_libraries(${PROJ_NAME} PRIVATE m)
