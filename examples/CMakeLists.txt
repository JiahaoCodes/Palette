set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(cli11_example cli11_example.cpp)
target_link_libraries(cli11_example PRIVATE CLI11::CLI11)

add_executable(spdlog_example spdlog_example.cpp)
target_link_libraries(spdlog_example PRIVATE spdlog::spdlog)

add_executable(fmt_example fmt_example.cpp)
target_link_libraries(fmt_example PRIVATE fmt::fmt)
