cmake_minimum_required(VERSION 3.15)
set(PROJ_NAME shortest_runtime_scheduler)
project(${PROJ_NAME})

  if(NOT CMAKE_BUILD_TYPE)
    set(default_build_type "Debug")
    message(STATUS "Set the build type to `${default_build_type}` as none was specified.")
    set(CMAKE_BUILD_TYPE ${default_build_type} CACHE STRING "Chooce the build type." FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
    "Debug" "Release" "MinSizeRel" "RelWithDebInfo")
  endif()
  message(STATUS "myProject Build Type: ${CMAKE_BUILD_TYPE}")

  add_executable(prime_${PROJ_NAME}
  ${CMAKE_CURRENT_SOURCE_DIR}/src/prime.c
  ${CMAKE_CURRENT_SOURCE_DIR}/src/prime_functions.c
  )
  add_executable(${PROJ_NAME}
  ${CMAKE_CURRENT_SOURCE_DIR}/src/scheduler_functions.c
  ${CMAKE_CURRENT_SOURCE_DIR}/src/main.c
)
target_include_directories(prime_${PROJ_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)
target_include_directories(${PROJ_NAME} PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/include)

file(COPY ${CMAKE_CURRENT_SOURCE_DIR}/config/processes.txt
     DESTINATION ${CMAKE_CURRENT_BINARY_DIR})
