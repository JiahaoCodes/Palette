from conan import ConanFile
from conan.tools.cmake import CMakeToolchain, cmake_layout


class PaletteConan(ConanFile):
    settings = "os", "arch", "compiler", "build_type"
    generators = "CMakeDeps"

    def requirements(self):
        self.requires("fmt/12.1.0")
        self.requires("cli11/2.7.2")
        self.requires("spdlog/1.17.0")

    def build_requirements(self):
        self.test_requires("gtest/1.17.0")
        self.test_requires("benchmark/1.9.4")

    def layout(self):
        cmake_layout(self, generator="Ninja")

    def generate(self):
        toolchain = CMakeToolchain(self, generator="Ninja")
        toolchain.user_presets_path = False
        toolchain.generate()
