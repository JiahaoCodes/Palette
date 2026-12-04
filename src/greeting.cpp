#include "greeting.h"

#include <fmt/format.h>

std::string make_greeting(std::string_view name)
{
    return fmt::format("Hello, {}!", name);
}
