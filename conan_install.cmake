cmake_minimum_required(VERSION 3.28)

if(NOT DEFINED CMAKE_BUILD_TYPE)
  set(CMAKE_BUILD_TYPE Release)
endif()

set(supported_build_types Debug Release RelWithDebInfo)
if(NOT CMAKE_BUILD_TYPE IN_LIST supported_build_types)
  message(FATAL_ERROR "CMAKE_BUILD_TYPE must be Debug, Release, or RelWithDebInfo.")
endif()

find_program(CONAN_EXECUTABLE NAMES conan REQUIRED)

if(NOT DEFINED CONAN_HOST_PROFILE)
  set(CONAN_HOST_PROFILE default)
endif()
if(NOT DEFINED CONAN_BUILD_PROFILE)
  # Native builds use the same toolchain for the application and build tools.
  set(CONAN_BUILD_PROFILE "${CONAN_HOST_PROFILE}")
endif()

if(CONAN_HOST_PROFILE STREQUAL "default" OR CONAN_BUILD_PROFILE STREQUAL "default")
  execute_process(
    COMMAND "${CONAN_EXECUTABLE}" profile detect --exist-ok
    WORKING_DIRECTORY "${CMAKE_CURRENT_LIST_DIR}"
    COMMAND_ERROR_IS_FATAL ANY
  )
endif()

set(common_profile "${CMAKE_CURRENT_LIST_DIR}/ci/profiles/common")
set(remote_args)
if(CONAN_OFFLINE)
  list(APPEND remote_args --no-remote)
endif()

# common defaults both contexts to Release; only host build_type is overridden.
execute_process(
  COMMAND "${CONAN_EXECUTABLE}" install .
    --profile:host "${CONAN_HOST_PROFILE}"
    --profile:host "${common_profile}"
    --profile:build "${CONAN_BUILD_PROFILE}"
    --profile:build "${common_profile}"
    --settings:host "build_type=${CMAKE_BUILD_TYPE}"
    --build=missing
    ${remote_args}
  WORKING_DIRECTORY "${CMAKE_CURRENT_LIST_DIR}"
  COMMAND_ERROR_IS_FATAL ANY
)
