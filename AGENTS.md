# Repository Guidelines

## Project Structure & Module Organization

Palette / Prism is a cross-platform C++20 learning project focused on CI/CD, with a planned rendering library and scene editor.

- `src/`: `prism_core` library headers/implementation and the `palette_sandbox` entry point.
- `tests/`: GoogleTest unit tests; `benchmarks/`: Google Benchmark performance checks.
- `examples/`: CLI11, spdlog, fmt, and Dear ImGui demonstrations.
- `ci/profiles/`: shared and platform-specific Conan profiles; `.github/workflows/ci.yml`: Windows, Linux, and macOS CI.
- `CMakePresets.json`, `conanfile.py`, and `conan_install.cmake`: build and dependency configuration.
- `PLAN.md`: roadmap and architectural decisions. No dedicated asset directory exists yet.

## Build, Test, and Development Commands

Prerequisites: CMake 3.28+, Conan 2, Ninja, and a C++20 compiler. Windows uses MSVC from a Visual Studio developer terminal; Linux uses GCC; macOS uses Apple Clang.

Run from the repository root:

```sh
cmake -DCMAKE_BUILD_TYPE=Debug -P conan_install.cmake
cmake --preset Debug
cmake --build --preset Debug
ctest --test-dir build/Debug --output-on-failure --no-tests=error
```

These install dependencies, configure, compile, and run unit tests. Supported presets are `Debug`, `Release`, and `RelWithDebInfo`; dependency installation must match the preset.

Run `./build/Debug/palette_sandbox` for the greeting example; append `.exe` on Windows. Build benchmarks with `cmake --build --preset Release --target prism_core_benchmarks` after installing/configuring Release, then run `./build/Release/prism_core_benchmarks`.

## Coding Style & Naming Conventions

Follow existing code: four-space C++/Python indentation, two-space CMake/JSON indentation, function braces on separate lines, and same-line control-flow braces. Use `snake_case` filenames/functions and the `prism` namespace for library code. Keep dependencies target-scoped in CMake and managed through Conan. No formatter or linter is currently configured; `.clangd` uses the generated compilation database.

## Testing Guidelines

Name test files `*_test.cpp` and use descriptive GoogleTest cases such as `PrismGreetingTest.FormatsName`. Add regression coverage for changed behavior. No numerical coverage threshold is configured. CI builds Release and runs CTest on all three platforms; benchmarks are built but not executed.

## Commit & Pull Request Guidelines

History uses short, imperative subjects such as `add windows release CI`; follow that style. Keep changes focused. PRs should explain behavior changes, link relevant issues, and report validation commands/results. Include screenshots for visible UI changes and disclose untested platforms.

## Contributor Workflow

Follow `PLAN.md`: explain new files, make small verifiable changes, and update the roadmap at milestones. Preserve unrelated local edits. Keep generated `build/`, `.cache/`, and `compile_commands.json` out of commits.
