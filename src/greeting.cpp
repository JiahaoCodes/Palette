#include "greeting.h"

#include <fmt/format.h>

namespace prism {

std::string make_greeting(std::string_view name)
{
    return fmt::format("Hello, {}!", name);
}

} // namespace prism
