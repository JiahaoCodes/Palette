# Palette / Prism

Palette 是一个以 CI/CD 学习为当前重点的 C++ 跨平台项目，长期方向是 Prism 渲染库与 Palette 场景编辑器。整体规划见 [PLAN.md](PLAN.md)。

当前保留最小问候示例，用于验证依赖安装、构建、单元测试和性能测试。`prism_core` 是库目标，公开函数位于 `prism` 命名空间；`palette_sandbox` 是示例程序，运行后输出 `Hello, Palette!`。目前尚未实现渲染功能，源码暂时保留在 `src/`，后续按实际需求拆分目录。

## 环境要求

在 Windows、Linux 和 macOS 上，先安装 CMake 3.28 或更新版本、Conan 2，以及 Ninja，并确保 `cmake`、`conan` 和 `ninja` 都可以从终端运行。编译器需要支持 C++20。

- Windows 使用 MSVC，在与目标架构匹配的 Visual Studio 开发者命令行中执行，例如 `x64 Native Tools Command Prompt`。
- Linux 仅支持 GCC。
- macOS 使用 Xcode 命令行工具提供的 Apple Clang。

## Conan profile：公共参数与工具链分开

[`ci/profiles/common`](ci/profiles/common) 是项目统一配置，由安装脚本在机器工具链 profile 之后组合，后面的配置覆盖前面的同名项：

```ini
[settings]
build_type=Release
compiler.cppstd=20

[options]
*:shared=False

[conf]
tools.cmake.cmaketoolchain:generator=Ninja
```

这使各机器默认使用 Release、标准 C++20（非 `gnu20`）、静态第三方库和 Ninja。`shared=False` 指提供该选项的依赖使用静态库；Windows 的 MSVC 运行时仍使用 `dynamic`（Release 为 `/MD`，Debug 为 `/MDd`），两者是不同设置。最终发布包如何携带运行时仍待打包阶段讨论。

以下文件是工具链样例，由安装脚本与 `common` 组合使用：

| 文件 | 工具链 | 架构 | 平台专属参数 |
|---|---|---|---|
| `ci/profiles/windows-msvc` | MSVC 19.4，Conan 记作 `194` | x86_64 | 动态 MSVC 运行时 |
| `ci/profiles/linux-gcc` | GCC 13 | x86_64 | libstdc++11，`gcc-13` / `g++-13` |
| `ci/profiles/macos-appleclang` | AppleClang 16 | armv8（Apple Silicon） | libc++ |

编译器版本和架构必须匹配实际环境。这些样例不会安装编译器；Linux 修改版本时也要修改 `compiler_executables`。macOS 使用当前 `xcode-select` 选中的工具链。除 Windows 本机工具链外，其他平台目前只验证 profile 解析，尚未验证真实构建。

普通本地开发可以沿用机器的 `default` profile，脚本会叠加公共配置，不修改全局 profile。需要明确选定工具链时，在项目根目录运行以下任意一条：

```sh
cmake -DCONAN_HOST_PROFILE=./ci/profiles/windows-msvc -P conan_install.cmake
cmake -DCONAN_HOST_PROFILE=./ci/profiles/linux-gcc -P conan_install.cmake
cmake -DCONAN_HOST_PROFILE=./ci/profiles/macos-appleclang -P conan_install.cmake
```

`host` 是目标程序运行的平台，`build` 是构建工具运行的平台；当前原生构建默认使用同一个工具链 profile，必要时可用 `CONAN_BUILD_PROFILE` 单独指定。公共配置会叠加到两个上下文；`CMAKE_BUILD_TYPE` 只覆盖 host 构建类型，build 工具默认仍为 Release。不要在 MSVC profile 中固定 `compiler.runtime_type`，让 Conan 按构建类型推导。

具体来说，`common` 中的 `build_type=Release` 通过 `--profile:build` 应用到 build 上下文；脚本仅用 `--settings:host build_type=...` 覆盖目标程序及其库依赖的构建类型。因此构建 Debug 应用时，host 为 Debug，build 仍为 Release。这不会改变外部已经安装的 CMake、Ninja 可执行文件的构建模式。

查看最终配置而不安装依赖（以 Windows 为例）：

```sh
conan profile show -pr:h ./ci/profiles/windows-msvc -pr:h ./ci/profiles/common -pr:b ./ci/profiles/windows-msvc -pr:b ./ci/profiles/common
```

预期 host/build 都显示 `compiler.cppstd=20`、`build_type=Release`、`*:shared=False` 和 Ninja。后续 CI 应明确指定匹配 runner 的工具链 profile；自动探测只用于本地起步。profile 的组合规则见 [Conan 官方文档](https://docs.conan.io/2/reference/config_files/profiles.html)。

## 安装 Conan 依赖

在项目根目录按需运行以下任意一条命令。省略 `CMAKE_BUILD_TYPE` 时使用 `Release`。

```sh
cmake -P conan_install.cmake
cmake -DCMAKE_BUILD_TYPE=Debug -P conan_install.cmake
cmake -DCMAKE_BUILD_TYPE=RelWithDebInfo -P conan_install.cmake
```

未显式指定工具链时，脚本会复用已有的 Conan `default` profile；若不存在则自动探测并创建，再叠加项目公共配置。Conan 会在缺少适用的预编译包时从源码构建依赖，并将工具链和依赖配置生成到 `build/<构建类型>/generators/`。指定 `-DCONAN_OFFLINE=ON` 可以只使用本地缓存，缺少依赖源码或二进制时可能失败。

从旧的 C++17 示例切换后，需要重新执行依赖安装和 CMake 配置；已有 `hello*` 可执行文件可能仍留在构建目录中，后续使用下文的新目标名称。

## 配置和构建

安装依赖后，使用同名的 CMake 预设。以下命令以 `RelWithDebInfo` 为例。

```sh
cmake --preset RelWithDebInfo
cmake --build --preset RelWithDebInfo
```

## 单元测试和性能测试

GoogleTest 和 Google Benchmark 由 Conan 安装，目标名称分别为 `prism_core_tests` 和 `prism_core_benchmarks`。用 `Debug` 构建并通过 CTest 运行单元测试。

```sh
cmake -DCMAKE_BUILD_TYPE=Debug -P conan_install.cmake
cmake --preset Debug
cmake --build --preset Debug
ctest --test-dir build/Debug --output-on-failure
```

用 `Release` 构建性能测试，测量 `prism::make_greeting` 处理 5 和 64 字节输入的耗时。

```sh
cmake -P conan_install.cmake
cmake --preset Release
cmake --build --preset Release --target prism_core_benchmarks
```

在 Windows 上运行 `.\build\Release\prism_core_benchmarks.exe`，在 Linux 和 macOS 上运行 `./build/Release/prism_core_benchmarks`。示例程序同目录下名为 `palette_sandbox`（Windows 带 `.exe` 后缀），预期输出 `Hello, Palette!`。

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
