# hello_fmt

## 环境要求

在 Windows、Linux 和 macOS 上，先安装 CMake 3.23 或更新版本、支持 `profile detect --exist-ok` 的 Conan 2，以及 Ninja，并确保 `cmake`、`conan` 和 `ninja` 都可以从终端运行。

- Windows 使用 MSVC，在与目标架构匹配的 Visual Studio 开发者命令行中执行，例如 `x64 Native Tools Command Prompt`。
- Linux 使用 GCC 或 Clang。
- macOS 使用 Xcode 命令行工具提供的 Apple Clang。

## 安装 Conan 依赖

在项目根目录按需运行以下任意一条命令。省略 `CMAKE_BUILD_TYPE` 时使用 `Release`。

```sh
cmake -P conan_install.cmake
cmake -DCMAKE_BUILD_TYPE=Debug -P conan_install.cmake
cmake -DCMAKE_BUILD_TYPE=RelWithDebInfo -P conan_install.cmake
```

脚本会复用已有的 Conan `default` profile，首次运行时若没有该 profile，会自动探测本机编译器并创建。Conan 会在缺少适用的预编译包时从源码构建依赖，并将工具链和依赖配置生成到 `build/<构建类型>/generators/`。

## 配置和构建

安装依赖后，使用同名的 CMake 预设。以下命令以 `RelWithDebInfo` 为例。

```sh
cmake --preset RelWithDebInfo
cmake --build --preset RelWithDebInfo
```

## 单元测试和性能测试

GoogleTest 和 Google Benchmark 由 Conan 安装。Conan profile 的 `compiler.cppstd` 需要设为 C++17 或更高版本。用 `Debug` 构建并通过 CTest 运行单元测试。

```sh
cmake -DCMAKE_BUILD_TYPE=Debug -P conan_install.cmake
cmake --preset Debug
cmake --build --preset Debug
ctest --test-dir build/Debug --output-on-failure
```

用 `Release` 构建性能测试，测量 `make_greeting` 处理 5 和 64 字节输入的耗时。

```sh
cmake -P conan_install.cmake
cmake --preset Release
cmake --build --preset Release --target hello_benchmarks
```

在 Windows 上运行 `.\build\Release\hello_benchmarks.exe`，在 Linux 和 macOS 上运行 `./build/Release/hello_benchmarks`。

## 在 VS Code 中同步编译数据库

编译数据库的同步由 `CMakeLists.txt` 自动完成，不依赖仓库中的 `.vscode` 配置。用 VS Code 打开项目根目录并安装 CMake Tools 扩展后，在命令面板中运行 `CMake: Select Configure Preset` 选择预设，再运行 `CMake: Configure` 即可。

配置阶段会在项目根目录创建指向 `build/<预设名>/compile_commands.json` 的符号链接，切换预设并重新配置后会自动指向新的构建目录。如果系统无法创建符号链接（例如 Windows 未开启开发者模式或没有管理员权限），则改为在构建时将文件复制到根目录，此时需要在配置后执行一次构建才会更新。根目录的 `compile_commands.json` 已在 `.gitignore` 中忽略。`.clangd` 中的 `CompilationDatabase: .` 让 clangd 从项目根目录读取这份编译数据库。

## 在 VS Code 中配置 clangd 路径

在本机开发时，在 VS Code 用户设置中把 `clangd.path` 指向本机的 clangd，例如 VS2022 自带的 clangd：

```json
{
  "clangd.path": "C:\\Program Files\\Microsoft Visual Studio\\2022\\...\\VC\\Tools\\Llvm\\x64\\bin\\clangd.exe"
}
```

通过 Remote - SSH 连接 Ubuntu 编译时，需要改为在**远程设置**中把 `clangd.path` 设为 `clangd`。连接远程后在命令面板运行 `Preferences: Open Remote Settings (JSON)`（或打开设置界面中的 `Remote [SSH: 主机名]` 标签页），写入：

```json
{
  "clangd.path": "clangd"
}
```

远程设置的优先级高于用户设置，因此连接远程时会自动使用远程值，本地的用户设置无需改动。若 `clangd` 不在远程的 `PATH` 中，则改为填写其绝对路径。
