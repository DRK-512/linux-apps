cmake_minimum_required(VERSION 3.15)
set(PROJ_NAME k_keypair)
project(${PROJ_NAME})

set(CMAKE_C_FLAGS "-Wall -Wextra -Werror")

add_executable(${PROJ_NAME} ${CMAKE_CURRENT_SOURCE_DIR}/src/functions.c ${CMAKE_CURRENT_SOURCE_DIR}/src/main.c)
target_include_directories(${PROJ_NAME} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_link_libraries(${PROJ_NAME} PRIVATE crypto)

add_custom_target(
    generateKey
    COMMAND openssl enc -aes-256-cbc -pass file:${CMAKE_CURRENT_SOURCE_DIR}/config/password.txt -P -pbkdf2 -md sha256 -nosalt > ${CMAKE_CURRENT_BINARY_DIR}/key.bin
    COMMENT "Generating encryption key"
)
