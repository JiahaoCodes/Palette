set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

add_executable(cli11_example cli11_example.cpp)
target_link_libraries(cli11_example PRIVATE CLI11::CLI11)

add_executable(spdlog_example spdlog_example.cpp)
target_link_libraries(spdlog_example PRIVATE spdlog::spdlog)

add_executable(fmt_example fmt_example.cpp)
target_link_libraries(fmt_example PRIVATE fmt::fmt)

find_package(glfw3 CONFIG REQUIRED)
find_package(OpenGL REQUIRED)

add_executable(imgui_example
  imgui_example.cpp
  "${IMGUI_BINDINGS_DIR}/imgui_impl_glfw.cpp"
  "${IMGUI_BINDINGS_DIR}/imgui_impl_opengl3.cpp"
)
target_include_directories(imgui_example PRIVATE "${IMGUI_BINDINGS_DIR}")
target_link_libraries(imgui_example PRIVATE imgui::imgui glfw OpenGL::GL)
if(APPLE)
  target_compile_definitions(imgui_example PRIVATE GL_SILENCE_DEPRECATION)
endif()
