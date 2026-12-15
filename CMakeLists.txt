cmake_minimum_required(VERSION 3.28)
project(Palette LANGUAGES CXX)

find_package(fmt CONFIG REQUIRED)
find_package(CLI11 CONFIG REQUIRED)
find_package(spdlog CONFIG REQUIRED)
find_package(imgui CONFIG REQUIRED)

add_library(prism_core STATIC src/greeting.cpp)
target_include_directories(prism_core PUBLIC "${CMAKE_CURRENT_SOURCE_DIR}/src")
target_compile_features(prism_core PUBLIC cxx_std_20)
set_target_properties(prism_core PROPERTIES CXX_EXTENSIONS OFF)
target_link_libraries(prism_core PRIVATE fmt::fmt)

add_executable(palette_sandbox src/main.cpp)
target_link_libraries(palette_sandbox PRIVATE prism_core)

add_subdirectory(examples)

include(CTest)
if(BUILD_TESTING)
  find_package(GTest CONFIG REQUIRED)
  find_package(benchmark CONFIG REQUIRED)

  add_executable(prism_core_tests tests/greeting_test.cpp)
  target_link_libraries(prism_core_tests PRIVATE prism_core GTest::gtest_main)

  include(GoogleTest)
  gtest_discover_tests(prism_core_tests DISCOVERY_MODE PRE_TEST)

  add_executable(prism_core_benchmarks benchmarks/greeting_benchmark.cpp)
  target_link_libraries(prism_core_benchmarks PRIVATE prism_core benchmark::benchmark)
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
