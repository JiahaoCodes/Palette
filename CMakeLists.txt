cmake_minimum_required(VERSION 3.23)
project(hello_fmt LANGUAGES CXX)

find_package(fmt CONFIG REQUIRED)

add_library(hello_greeting STATIC src/greeting.cpp)
target_include_directories(hello_greeting PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/src")
target_compile_features(hello_greeting PUBLIC cxx_std_17)
target_link_libraries(hello_greeting PRIVATE fmt::fmt)

add_executable(hello src/main.cpp)
target_link_libraries(hello PRIVATE hello_greeting)

include(CTest)
if(BUILD_TESTING)
  find_package(GTest CONFIG REQUIRED)
  find_package(benchmark CONFIG REQUIRED)

  add_executable(hello_tests tests/greeting_test.cpp)
  target_link_libraries(hello_tests PRIVATE hello_greeting GTest::gtest_main)

  include(GoogleTest)
  gtest_discover_tests(hello_tests DISCOVERY_MODE PRE_TEST)

  add_executable(hello_benchmarks benchmarks/greeting_benchmark.cpp)
  target_link_libraries(hello_benchmarks PRIVATE hello_greeting benchmark::benchmark)
endif()

# Expose the current preset's compile_commands.json in the source root for clangd.
if(CMAKE_EXPORT_COMPILE_COMMANDS)
  set(_compile_commands "${CMAKE_BINARY_DIR}/compile_commands.json")
  set(_compile_commands_root "${CMAKE_SOURCE_DIR}/compile_commands.json")

  file(REMOVE "${_compile_commands_root}")
  file(CREATE_LINK "${_compile_commands}" "${_compile_commands_root}" SYMBOLIC RESULT _link_result)

  if(NOT _link_result STREQUAL "0")
    # Creating symlinks on Windows usually requires elevated privileges, so fall
    # back to refreshing a copy on every build.
    add_custom_target(update_compile_commands ALL
      COMMAND ${CMAKE_COMMAND} -E copy_if_different
              "${_compile_commands}" "${_compile_commands_root}"
      COMMENT "Updating compile_commands.json in the source directory"
      VERBATIM)
  endif()
endif()
