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
