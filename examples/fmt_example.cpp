#include <fmt/format.h>

#include <string>

int main()
{
    // Format each RGB channel as two uppercase hexadecimal digits.
    const std::string color = fmt::format("#{:02X}{:02X}{:02X}", 4, 132, 224);

    // Align the columns and print the opacity to one decimal place.
    fmt::print("{:<12} {:>7} {:>9}\n", "Swatch", "Hex", "Opacity");
    fmt::print("{:<12} {:>7} {:>8.1f}%\n", "Ocean", color, 87.5);
}
