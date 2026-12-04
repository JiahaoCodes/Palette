cmake_minimum_required(VERSION 3.23)

if(NOT DEFINED CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

set(supported_build_types Debug Release RelWithDebInfo)
if(NOT CMAKE_BUILD_TYPE IN_LIST supported_build_types)
  message(FATAL_ERROR "CMAKE_BUILD_TYPE must be Debug, Release, or RelWithDebInfo.")
endif()

find_program(CONAN_EXECUTABLE NAMES conan REQUIRED)

execute_process(
  COMMAND "${CONAN_EXECUTABLE}" profile detect --exist-ok
  WORKING_DIRECTORY "${CMAKE_CURRENT_LIST_DIR}"
  COMMAND_ERROR_IS_FATAL ANY
)

execute_process(
  COMMAND "${CONAN_EXECUTABLE}" install .
    --settings:host "build_type=${CMAKE_BUILD_TYPE}"
    --build=missing
  WORKING_DIRECTORY "${CMAKE_CURRENT_LIST_DIR}"
  COMMAND_ERROR_IS_FATAL ANY
)
