#include <CLI/CLI.hpp>

#include <iostream>
#include <string>

int main(int argc, char* argv[])
{
    CLI::App app{"Print a greeting one or more times"};

    std::string name = "Palette";
    int count = 1;
    bool excited = false;

    app.add_option("-n,--name", name, "Name to greet")->capture_default_str();
    app.add_option("-c,--count", count, "Number of greetings")
        ->check(CLI::Range(1, 5))
        ->capture_default_str();
    app.add_flag("-e,--excited", excited, "End each greeting with an exclamation mark");

    // CLI11 handles --help and reports invalid arguments before the loop runs.
    CLI11_PARSE(app, argc, argv);

    for (int i = 0; i < count; ++i) {
        std::cout << "Hello, " << name << (excited ? '!' : '.') << '\n';
    }
}
