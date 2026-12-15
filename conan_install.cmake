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

foreach(profile_variable IN ITEMS CONAN_HOST_PROFILE CONAN_BUILD_PROFILE)
  if("${${profile_variable}}" STREQUAL "")
    message(FATAL_ERROR
      "${profile_variable} is empty. In PowerShell, quote the entire argument, "
      "for example: \"-D${profile_variable}=./ci/profiles/windows-msvc\""
    )
  endif()
endforeach()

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
set(system_package_args)
if(CONAN_INSTALL_SYSTEM_DEPS)
  list(APPEND system_package_args
    --conf:host tools.system.package_manager:mode=install
    --conf:host tools.system.package_manager:sudo=True
  )
endif()

# common defaults both contexts to Release; only host build_type is overridden.
message(STATUS "Conan host profile: ${CONAN_HOST_PROFILE}")
message(STATUS "Conan build profile: ${CONAN_BUILD_PROFILE}")
execute_process(
  COMMAND "${CONAN_EXECUTABLE}" install .
    --profile:host "${CONAN_HOST_PROFILE}"
    --profile:host "${common_profile}"
    --profile:build "${CONAN_BUILD_PROFILE}"
    --profile:build "${common_profile}"
    --settings:host "build_type=${CMAKE_BUILD_TYPE}"
    --build=missing
    ${remote_args}
    ${system_package_args}
  WORKING_DIRECTORY "${CMAKE_CURRENT_LIST_DIR}"
  COMMAND_ERROR_IS_FATAL ANY
)
