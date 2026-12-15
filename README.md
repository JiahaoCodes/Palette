# Palette / Prism

Palette 是一个 C++20 跨平台项目，当前重点是 CI/CD 和第三方库集成，长期方向是 Prism 渲染库与 Palette 场景编辑器。整体规划见 [PLAN.md](PLAN.md)。

当前包含最小核心库、问候程序、第三方库示例、单元测试和性能测试，尚未实现 Prism 渲染库与场景编辑器。

## 环境要求

安装 CMake 3.28+、Conan 2 和 Ninja，并确保它们位于 `PATH` 中。Conan 版本建议与 [CI](.github/workflows/ci.yml) 保持一致，当前为 2.29.1。

本地开发和 CI 统一使用仓库中的平台 profile：

| 平台 | 工具链与架构 | Conan profile |
|---|---|---|
| Windows | VS2022 / MSVC 19.4（Conan `194`），x86_64 | [windows-msvc](ci/profiles/windows-msvc) |
| Linux | GCC 13（`gcc-13` / `g++-13`），x86_64 | [linux-gcc](ci/profiles/linux-gcc) |
| macOS | AppleClang 16，Apple Silicon | [macos-appleclang](ci/profiles/macos-appleclang) |

Windows 在 VS2022 x64 开发者终端中执行命令；macOS 通过 `xcode-select` 选择对应的 Xcode（CI 使用 Xcode 16.2）。profile 不会安装编译器，工具链版本与架构需要与实际环境匹配。

## 安装依赖、构建与测试

以下命令均在项目根目录执行。

先按平台选择一条依赖安装命令：

```sh
# Windows
cmake -DCMAKE_BUILD_TYPE=Release "-DCONAN_HOST_PROFILE=./ci/profiles/windows-msvc" -P conan_install.cmake

# Linux：允许 Conan 通过系统包管理器安装 OpenGL、X11/XCB 开发包，可能需要 sudo
cmake -DCMAKE_BUILD_TYPE=Release "-DCONAN_HOST_PROFILE=./ci/profiles/linux-gcc" -DCONAN_INSTALL_SYSTEM_DEPS=ON -P conan_install.cmake

# macOS
cmake -DCMAKE_BUILD_TYPE=Release "-DCONAN_HOST_PROFILE=./ci/profiles/macos-appleclang" -P conan_install.cmake
```

[`conan_install.cmake`](conan_install.cmake) 自动叠加 [`ci/profiles/common`](ci/profiles/common)，统一使用 C++20、静态第三方库和 Ninja。原生构建的 host/build 使用同一平台 profile，build 工具依赖保持 Release；Windows 的 MSVC 运行时使用动态链接。

随后在所有平台使用相同命令配置、构建和运行单元测试：

```sh
cmake --preset Release
cmake --build --preset Release
ctest --test-dir build/Release --output-on-failure --no-tests=error
```

支持 `Debug`、`Release` 和 `RelWithDebInfo`。切换构建类型时，将依赖安装命令中的 `CMAKE_BUILD_TYPE`、CMake 预设和 CTest 目录中的 `Release` 统一替换为目标类型，并重新执行上述流程。依赖配置生成到 `build/<构建类型>/generators/`。

依赖版本以 [`conanfile.py`](conanfile.py) 为准，缺少预编译包时由 Conan 从源码构建。安装时可在 `-P` 前添加 `-DCONAN_OFFLINE=ON` 仅使用本地缓存；已备齐 Linux 系统开发包时可省略 `-DCONAN_INSTALL_SYSTEM_DEPS=ON`。

## 示例与性能测试

默认构建包含以下程序；`prism_core` 为核心库，`prism_core_tests` 通过上面的 CTest 命令运行。

| 可执行目标 | 用途 | 输出目录 |
|---|---|---|
| `palette_sandbox` | 输出 `Hello, Palette!` | `build/<构建类型>/` |
| `cli11_example` | 命令行参数解析与校验 | `build/<构建类型>/examples/` |
| `spdlog_example` | 控制台日志与级别过滤 | `build/<构建类型>/examples/` |
| `fmt_example` | 字符串格式化与对齐 | `build/<构建类型>/examples/` |
| `imgui_example` | ImGui Demo、窗口停靠和多窗口 | `build/<构建类型>/examples/` |
| `prism_core_benchmarks` | 测量问候函数处理不同长度输入的耗时 | `build/<构建类型>/` |

例如，在 PowerShell 中运行 Release 程序：

```powershell
.\build\Release\examples\cli11_example.exe --name Prism --count 2 --excited
.\build\Release\examples\imgui_example.exe
.\build\Release\prism_core_benchmarks.exe
```

Linux/macOS 使用 `./build/Release/...`，省略 `.exe` 后缀。只编译某个目标时，在构建命令后追加 `--target <目标名>`。

`imgui_example` 使用 GLFW + OpenGL 3 后端，需要支持 OpenGL 3.0 的图形环境（macOS 为 3.2）。拖动窗口标题栏可停靠或移出主窗口，`Background` 控件可调整空白停靠区域的清屏颜色。

## CI

[GitHub Actions](.github/workflows/ci.yml) 在推送到 `master`、向 `master` 提交 PR 或手动触发时运行 Windows、Linux 和 macOS 的 Release 构建与单元测试。CI 使用上述平台 profile 和构建流程，并通过独立的 Conan 缓存从 ConanCenter 安装依赖。

性能测试和图形示例参与编译，CI 不执行性能测试或图形交互测试。

## VS Code

安装 CMake Tools 和 clangd 扩展。完成依赖安装后，使用 `CMake: Select Configure Preset` 选择对应构建类型，再执行配置和构建。

CMake 自动将当前构建的 `compile_commands.json` 链接到项目根目录；无法创建符号链接时，在构建阶段复制更新。[`.clangd`](.clangd) 从根目录读取编译数据库，切换预设后需重新配置并构建。

在用户设置中将 `clangd.path` 指向本机的 clangd。通过 Remote - SSH 开发时，在远程设置中指定远程 clangd 的路径；若其位于远程 `PATH` 中，填写 `clangd` 即可。
