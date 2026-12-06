# Palette / Prism 项目规划

> 状态：CI 已扩展为 Windows/Linux/macOS Release 三平台矩阵，待远端验收；尚未开始渲染实现
> 最后更新：2026-12-07
> 定位：以 CI/CD 学习为主线、以跨平台渲染库与场景编辑器为载体的练习项目，未来可能演进为正式项目。
> 许可证：MIT

---

## 1. 项目定位与学习目标

Palette 不是为了对标 bgfx 的功能规模，而是为了在真实工程中把 CI/CD 的完整链路走一遍：

- 写代码 → 提交 → 自动格式化/静态检查 → 多平台构建 → 自动测试 → 打包 → 打标签发布
- 理解流水线、矩阵构建、缓存、构建产物、凭据管理、可复现构建
- 为未来迁移到自建 GitLab、扩展为正式项目打基础

**当前推进方式（2026-12-06 确认）**：长期方向保持；近期以现有最小示例完成 CI/CD，再开始正式渲染与编辑器代码。先对齐 Palette/Prism 命名，保留现有 `src/`、`tests/`、`benchmarks/` 结构，不提前铺设渲染模块。当前目标为 `prism_core`、`palette_sandbox`、`prism_core_tests`、`prism_core_benchmarks`，库函数使用 `prism` 命名空间。

### 1.1 工作约定（学习优先）

1. **小步前进**：每个开发步骤只新增约 4–6 个文件，或只做一类改动。
2. **先解释、后创建**：新增文件前说明它的职责和与其他文件的关系。
3. **每步可验证**：每个步骤结束都必须有一条明确的验证命令和预期结果。
4. **文档同步**：里程碑完成后更新本文件；不把重要决定只留在对话里。
5. **平台中立**：构建/测试/打包逻辑放在 CMake Presets 和脚本里，CI YAML 只做调度。
6. **不过度设计**：抽象由真实需求驱动；渲染库先做“能验证的最小闭环”。

---

## 2. 名称与首版范围

| 名称 | 用途 |
|---|---|
| **Palette** | 项目名；场景编辑器应用 |
| **Prism** | 渲染库名 |
| `prism_core` | RHI 抽象、资源、数学、日志，不依赖具体图形 API |
| `prism_gl` | OpenGL 后端 |
| `prism_vk` | Vulkan 后端 |
| `palette_sandbox` | 最小渲染示例（GLFW） |
| `palette_editor` | wxWidgets 场景编辑器 |

C++ 命名空间：`prism`（渲染库）、`palette`（编辑器/应用）。

首版目标（按顺序）：

1. 可构建、可单测、可打包的最小工程闭环。
2. GitHub Actions 三平台构建 + 测试 + 打包 + Release。
3. OpenGL 窗口与清屏/三角形。
4. Vulkan 后端与运行时后端选择。
5. wxWidgets 编辑器基础布局与视口。

明确不做（首版）：完整引擎、材质/资产管理、后处理、动画、Metal/DX 后端、安装器、自动部署。

---

## 3. 架构原则

- 分层依赖：`palette_editor` → `prism_core` + 后端；`prism_gl/vk` → `prism_core`；`prism_core` 不包含 GL/VK 头文件。
- 后端通过注册/工厂选择，编译期用 CMake option 控制是否启用。
- 窗口库（GLFW）只出现在 sandbox 和平台适配层，不进入 `prism_core`。
- 未来增加 `engine/` 层（场景、材质、资源管线）时，不修改渲染库的公开接口。
- 第三方依赖全部通过 Conan 获取；仓库内不 vendor 大型库。

---

## 4. 托管、成本与凭据安全

### 4.1 公开仓库 vs 私有仓库

| 维度 | 公开仓库 | 私有仓库 |
|---|---|---|
| GitHub Actions 标准 runner | 免费，无分钟额度 | Free 计划 2000 分钟/月 |
| macOS runner 计费 | 免费 | 按 10 倍分钟计费 |
| Windows runner 计费 | 免费 | 按 2 倍分钟计费 |
| Fork PR 的 secrets | 默认不注入 | 默认不注入（无 fork 场景时差异小） |
| 代码与依赖版本 | 公开 | 不公开 |

结论：**已确认使用公开仓库**。成本最低，也方便展示流水线成果。

### 4.2 关键认识：私有仓库并不能保护 CI 中的令牌

Secrets 是加密存储的，但**工作流代码在运行时可以读取并外发**。真正的防线是：

- 给 CI 使用**专用、最小权限**的 Artifactory 账号或访问令牌（只读拉取；发布另用受限令牌）。
- 发布任务使用 GitHub Environment secrets，并配置 required reviewers。
- 禁止使用 `pull_request_target` 执行不可信代码；fork PR 默认拿不到 secrets。
- `main` 分支保护：必需 PR、必需检查、限制直接推送。
- 令牌定期轮换，开启 Artifactory 审计日志。
- 仓库文档不记录内部地址、账号、令牌。

**当前决定（2026-12-04）**：Artifactory 暂不配置 HTTPS，接受明文传输风险。缓解措施：CI 使用只读账号/令牌、限制权限、定期轮换、开启审计日志；未来有条件再切 HTTPS。

### 4.3 当前 Conan 环境（2026-12-04 实测）

- Conan 2.29.1。
- 私有远程：Artifactory 的 virtual 仓库 + local 仓库；另有 conancenter。
- 本机默认 profile：Windows / MSVC 19.4 / x86_64 / Release / C++17 / dynamic runtime。
- Artifactory 公网可达（ping 返回 200）。
- 已能看到 `glfw/3.4`、`wxwidgets/3.2.12`、`gtest/1.16.0` 等 recipe；wxwidgets 已有 macOS arm64、Linux 等二进制包。
- **风险（已接受，暂缓处理）**：当前 remote 使用 HTTP，凭据会在公网明文传输。你决定暂不配置 HTTPS；用只读令牌、最小权限、定期轮换和审计日志缓解，后续再切 HTTPS。
- 待办：创建 CI 只读账号；核对目标 profile 的二进制覆盖；决定哪些包由 CI 构建并上传。

---

## 5. 未来迁移到自建 GitLab

设计原则：**YAML 薄、逻辑厚**。

- 所有构建/测试/打包步骤沉淀到 `CMakePresets.json` + `ci/scripts/`。
- 凭据用环境变量注入：`CONAN_REMOTE_URL`、`CONAN_LOGIN_USERNAME`、`CONAN_PASSWORD`。
- 避免 GitHub 专属能力；必须使用时封装为脚本（`gh` / `glab`）。
- Linux 构建尽早容器化，本地/GitHub/GitLab 共用镜像。

| GitHub Actions | GitLab CI |
|---|---|
| workflow / job | pipeline / job（stages） |
| `strategy.matrix` | `parallel:matrix` |
| `actions/cache` | `cache:` |
| `upload-artifact` | `artifacts:` |
| Repository/Environment secrets | CI/CD Variables（masked/protected） |
| `needs` | `needs` / `stages` |
| `GITHUB_TOKEN` | `CI_JOB_TOKEN` |
| `gh release create` | `release:` |

限制：自建 GitLab 若只有 Linux 服务器，macOS 构建需要额外的 Mac runner；否则保留 GitHub 的 macOS 任务，形成混合流水线。

---

## 6. 技术选型

| 领域 | 选择 | 状态 |
|---|---|---|
| 构建 | CMake ≥ 3.28（本地 3.31）+ Ninja + CMakePresets | 已确认 |
| 配置策略 | 单配置 Ninja；已有 Release、Debug、RelWithDebInfo 独立 preset/目录 | 已接入 |
| 语言 | C++20 | 已确认 |
| 依赖 | Conan 2 + Artifactory（virtual 读、local 写） | 已确认环境 |
| 图形 | 自研 RHI；OpenGL 4.1 Core + Vulkan 1.2 | 已定方向 |
| 窗口（sandbox） | GLFW 3.4 | 待接入 |
| GUI | wxWidgets 3.2.12 | 已确认 |
| 测试 | GoogleTest 1.17.0 + CTest；Google Benchmark 1.9.4 | 已接入最小示例 |
| 质量 | clang-format + clang-tidy | 待接入 |
| CI | GitHub Actions；已创建三平台 Release 矩阵，后续加入 Linux Debug 与缓存 | 待远端验收 |
| 打包 | CPack；首版 zip/tar.gz | 待讨论 |
| 版本 | git tag → semver → 编译期注入 | 待实现 |
| 工具链 | Windows：MSVC 19.4 + Ninja；Linux：仅 GCC；macOS：AppleClang | 已确认 |

---

### 6.1 当前 Conan 配置约定

- `ci/profiles/common` 统一 C++20、默认 Release、第三方依赖 `shared=False` 与 Ninja；由安装脚本在工具链 profile 之后叠加。
- 提供 Windows/MSVC 194、Linux/GCC 13、macOS arm64/AppleClang 16 工具链 profile；Linux 仅保留 GCC。CI 分别选择 windows-2022/MSVC 14.4、ubuntu-24.04/GCC 13、macos-15 arm64/Xcode 16.2；macOS 显式使用系统 clang，版本与架构匹配检查随 CI 执行。
- 编译器、标准库、架构保留必要的平台差异；Windows 保持动态 MSVC 运行时。这里的依赖静态库策略不等于最终发布产物的运行时打包决策。
- 本地默认复用机器 `default` profile，再叠加公共配置，不修改全局 profile。CI 已明确指定工具链 profile。
- 安装脚本通过 `CONAN_HOST_PROFILE` / `CONAN_BUILD_PROFILE` 选择工具链；原生构建默认相同，build 工具保持 Release，host 构建类型由 `CMAKE_BUILD_TYPE` 决定。
- profiles 不能代替依赖 lockfile；lockfile、远程仓库接入和缓存策略继续按 CI/CD 阶段推进。
- 2026-12-06 验证：当时四份工具链样例 × 三种构建类型的 profile 解析通过（Linux/Clang 样例后续已移除）；本机 Windows/MSVC 194 的 Release、Debug 离线依赖安装、配置、构建及各 2 个单元测试通过，sandbox 输出 `Hello, Palette!`，Release 性能测试可运行。

---

## 7. 目标仓库结构

```text
Palette/
├─ CMakeLists.txt
├─ CMakePresets.json
├─ conanfile.py
├─ conan.lock
├─ cmake/                  # 编译选项、警告、版本注入
├─ ci/
│  ├─ profiles/            # 各工具链 Conan profile
│  ├─ scripts/             # 平台无关流程脚本
│  └─ docker/              # Linux 构建镜像（后期）
├─ modules/
│  ├─ render_core/         # prism_core
│  ├─ render_gl/           # prism_gl
│  └─ render_vk/           # prism_vk
├─ apps/
│  ├─ sandbox/             # palette_sandbox
│  └─ editor/              # palette_editor
├─ tests/
├─ assets/
├─ docs/
└─ .github/workflows/
```

M0 只创建其中的最小子集，不一次性铺满。

上面是长期目标结构。当前示例继续使用 `src/`、`tests/`、`benchmarks/`，已提前加入 `ci/profiles/`；正式渲染代码开始时再逐步拆出 `modules/` 和 `apps/`。

---

## 8. CI/CD 流水线设计

### 8.1 触发

当前实现：`.github/workflows/ci.yml` 在推送 `master`、向 `master` 创建/更新 PR 时触发，并支持默认分支上的手动运行。`build-test` 矩阵包含 Windows/MSVC x64 Release、Linux/GCC x64 Release、macOS/AppleClang arm64 Release 三个条目，复用依赖安装、配置、编译和单元测试步骤。Windows 使用 PowerShell，Linux/macOS 使用 Bash；`fail-fast: false` 使一个平台失败时其他平台仍继续执行。每个任务使用 ConanCenter 与独立 Conan 目录，暂不接入自建 Artifactory，不配置额外 Secrets。下面的质量门禁、第四个矩阵条目、产物和发布流程属于后续目标。

2026-12-07 本地验证：actionlint 检查通过，7 个 PowerShell `run` 步骤语法解析通过；在全新 Conan 缓存中仅使用 ConanCenter，成功安装依赖并重放 Release 配置、编译和测试命令，当前 2 个测试全部通过，sandbox 输出 `Hello, Palette!`。GitHub runner 上的首次运行及受控测试失败验证尚未执行。

```text
PR / push:
  format ─┐
          ├─> build-test 矩阵 ─> 上传构建产物
  tidy   ─┘

tag v*:
  build-test 矩阵 ─> release（汇总产物 → GitHub Release）
```

### 8.2 Jobs

- **format**：Ubuntu，固定版本 clang-format，`--dry-run --Werror`。
- **build-test**：矩阵
  - Windows / MSVC 19.4 + Ninja / Release
  - Ubuntu / GCC / Release
  - Ubuntu / GCC / Debug
  - macOS arm64 / AppleClang / Release

  步骤：初始化编译环境（Windows 需 MSVC 开发环境）→ conan install（lockfile + 私有仓库）→ CMake configure/build → ctest（JUnit XML）→ CPack → 上传 artifact。

  Windows 使用 Ninja 时，CI 需要先执行 `VsDevCmd.bat`（或等价的 action/脚本）把 `cl`、Windows SDK 和库路径放入环境；本地 IDE 的零配置方案在 M0.2 实测。
- **tidy**：Ubuntu + clang-tidy，复用 `compile_commands.json`，初期只扫 `prism_core`。
- **release**：仅 tag 触发，下载产物，`gh release create` 附加压缩包。

### 8.3 缓存

- Conan：私有 Artifactory 是主力二进制缓存；GitHub cache 仅兜底（键：lockfile 哈希 + OS）。
- 编译缓存：Linux/macOS ccache，Windows sccache。
- 不缓存 build 目录。
- 固定 runner 镜像和工具版本，避免“代码没改却红了”。

### 8.4 测试分层

- 门禁：纯 CPU 单测（数学、版本、资源生命周期、后端注册），三平台全跑。
- OpenGL 冒烟：Linux `xvfb-run` + Mesa llvmpipe，初期 `continue-on-error`。
- Vulkan：先保证编译；有 lavapipe 时跑校验层冒烟，暂不设门禁。
- macOS：无窗口服务器，只做编译 + 单测 + 打包。

### 8.5 发布

- 版本来自 tag（`v0.1.0`）。
- 产物命名包含 OS/arch/配置。
- 先发布 zip/tar.gz；安装器和平台原生包后续讨论。

---

## 9. 里程碑（小步版）

| 步骤 | 内容 | 新增/修改文件 | 验收 |
|---|---|---|---|
| M0.1 | 仓库元数据 | 已有 `.gitignore`、`README.md`；`LICENSE` 待补 | README 说明当前示例与长期方向；补齐 MIT 文件后完成此项 |
| M0.2 | 最小 CMake 工程（单配置 Ninja） | 已有根 CMake、三个 presets、`src/`；名称对齐 Palette/Prism | 本机 configure + build 成功；正式模块拆分后置 |
| M0.3 | Conan + GoogleTest | 已有 `conanfile.py`、`tests/`；另有 `benchmarks/` | `ctest` 全绿；性能测试可运行 |
| M1.1 | 单平台 CI | 已创建 `.github/workflows/ci.yml`，Windows/MSVC x64 Release | 待推送后在 Actions 验证构建 + 测试通过，并验证测试失败可使 CI 失败 |
| M1.2 | 矩阵 + 缓存 | 已加入三平台 Release 矩阵；Linux Debug 与缓存待加入 | 先验收三平台，再完成 4 个组合与缓存验证 |
| M1.3 | 产物 + badge | 修改 `ci.yml`、`README.md` | 可下载 artifact，README 显示 badge |
| M2.1 | Conan profiles + lockfile | 公共 profile 与工具链样例已提前加入；`conan.lock` 待实现 | 本机与 CI 使用一致配置策略并锁定依赖 |
| M2.2 | CI 私有仓库接入 | 修改 workflow + 文档 | CI 命中 Artifactory 二进制 |
| M3.1 | 格式检查 | `.clang-format`、CI job（约 2 个） | 格式不通过时 job 失败 |
| M3.2 | 静态分析 | `.clang-tidy`、CI job（约 2 个） | tidy 报告可下载 |
| M4.1 | CPack 打包 | `cmake/packaging.cmake`、修改根 CMake（约 2 个） | 本地生成 zip/tar.gz |
| M4.2 | tag 发布 | `.github/workflows/release.yml`（1 个） | tag 触发 GitHub Release |
| M5 | 窗口 + OpenGL | GLFW 依赖、sandbox 源码（约 4–6 个） | 清屏/三角形，Linux 冒烟接入 |
| M6 | RHI + Vulkan | 后端接口与 VK 实现（分批，每批 4–6 个） | 双后端编译，运行时切换 |
| M7 | wxWidgets 编辑器 | 主窗口、面板、视口（分批） | 基础编辑器可用，CI 构建通过 |
| M8 | 工程化增强 | 文档、模板、nightly 等 | 持续维护 |

预计：M0–M4 约 1–2 周（业余时间），M5–M7 约 1–2 个月。渲染库功能按需增长。

---

## 10. 风险与取舍

- **Actions 成本**：已确认使用公开仓库，标准 runner 免费。
- **Artifactory 公网暴露（已接受）**：当前 HTTP 明文；暂不配置 HTTPS，使用只读 CI 账号、最小权限、定期轮换和审计日志缓解。
- **Windows IDE 的 MSVC 环境**：Ninja 需要 `cl` 在环境中；VS2022 通常自动处理，VSCode 直接打开可能找不到编译器。M0.2 实测，必要时加入项目级环境引导脚本。
- **wxWidgets 构建成本**：首次构建慢，Linux 需要 GTK 开发包；需预编译并推送私有仓库。
- **无 GPU 的 CI**：渲染效果不能作为门禁；用编译 + CPU 单测 + 软件渲染冒烟。
- **Vulkan on macOS**：需 MoltenVK；RHI 预留 Metal 后端空间。
- **矩阵/缓存维护**：先验收当前三平台 Release，后续加入 Linux Debug 形成 4 个组合，再逐步加入缓存。
- **学习节奏**：每步文件少、验证明确，避免“一次生成太多、细节丢失”。

---

## 11. 待决事项

- [x] **工具链**：Windows 使用 MSVC 19.4 + Ninja；Windows CI 也使用 Ninja；暂不使用 clang-cl；macOS 先 arm64；Linux 仅 GCC。
- [x] **配置策略**：暂不做多配置生成器；单配置 Ninja，Release、Debug、RelWithDebInfo 各用独立 preset/目录。
- [x] **C++ 标准**：C++20。
- [x] **wxWidgets 版本**：3.2.12。
- [x] **公开仓库**：使用公开仓库。
- [x] **MIT 版权人**：songjiahao（2026）。
- [ ] **打包格式**：首版 zip/tar.gz 的具体内容；Windows 运行时是静态还是动态；macOS 是否 .app bundle；Linux 是否后续 AppImage。
- [ ] **Artifactory 只读账号**：创建 CI 专用只读账号/令牌（HTTPS 暂缓）。
- [ ] **GitHub 仓库名**：`palette`？

---

## 12. 下一步

1. ~~讨论并确定工具链~~（已完成）。
2. 推送三平台矩阵更新，在 Actions 验证 Windows、Linux、macOS 的 Release 依赖安装、构建与单元测试；再以一次受控测试失败验证失败路径并恢复。`LICENSE` 仍待补齐。
3. 按 M1–M4 逐步加入矩阵、缓存、质量检查、打包和发布；暂不开始渲染实现。
4. 打包目标与首版产物形态在 M4 前讨论。

---

## 13. 变更记录

| 日期 | 变更 |
|---|---|
| 2026-12-04 | 初稿；确定 Palette/Prism 命名、MIT 协议、公开仓库倾向；记录 Conan 环境实测结果 |
| 2026-12-04 | 确定 Windows MSVC 19.4 + Ninja（本地与 CI）、C++20、wxWidgets 3.2.12、macOS arm64、公开仓库、MIT © songjiahao；暂不做多配置与 clang-cl；Artifactory HTTPS 风险暂缓 |
| 2026-12-06 | 确认长期方向不变，近期先完成 CI/CD，再进入正式项目代码；现有示例对齐 Palette/Prism 命名与 C++20，保留三个单配置 presets；加入项目公共 Conan profile 与平台工具链样例，更新现状及下一步 |
| 2026-12-06 | 确认 Linux 仅支持 GCC，移除 Linux/Clang profile，规划中的 Linux Debug 构建改用 GCC；构建矩阵仍为 4 个组合，clang-format、clang-tidy 和 clangd 工具继续保留 |
| 2026-12-07 | 创建首条 Windows/MSVC x64 Release CI：准备 Python 3.12、Conan 2.29.1 和 MSVC 14.4 环境，复用预装 CMake/Ninja，使用 ConanCenter；支持 master push、PR 和手动触发，待远端运行验收；暂缓 Artifactory 接入 |
| 2026-12-07 | 首次远端 CI 在依赖安装时报告空 profile；本地复现 PowerShell 拆分未加引号的 `-D...=./...` 参数，修复 workflow 与文档中的引号，安装脚本增加空 profile 检查和 profile 选择日志；待推送修复后远端复跑 |
| 2026-12-07 | 修复验证：通过 pip 安装 Conan 2.29.1，在 PowerShell 中使用无 default profile 的独立 Conan 目录和已有公开依赖缓存，依赖安装脚本、Release 配置/构建及 2 个单元测试通过；空 host/build profile 的提前报错与 actionlint 检查通过 |
| 2026-12-07 | CI 扩展为三平台 Release 矩阵：新增 ubuntu-24.04/GCC 13 与 macos-15 arm64/Xcode 16.2（AppleClang 16）；按平台选择 shell 与 profile，macOS profile 显式指定系统 clang，关闭矩阵 fail-fast；实际 Linux/macOS 构建待远端验收 |
| 2026-12-07 | 三平台矩阵静态验证：actionlint 通过；渲染后的 Windows 7 个 PowerShell 步骤、Linux 7 个及 macOS 8 个 Bash 步骤语法检查通过，三份组合 profile 均解析为预期编译器、架构、Release 与 C++20；本轮未执行实际 Linux/macOS 构建 |
