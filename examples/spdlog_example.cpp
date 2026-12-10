#include <spdlog/sinks/stdout_color_sinks.h>
#include <spdlog/spdlog.h>

int main()
{
    auto logger = spdlog::stdout_color_mt("palette");
    // Show time, logger name, colored severity, and the formatted message.
    logger->set_pattern("[%H:%M:%S] [%n] [%^%l%$] %v");
    logger->set_level(spdlog::level::info);

    const int swatch_count = 3;
    logger->debug("This debug message is filtered out");
    logger->info("Loaded {} swatches", swatch_count);
    logger->warn("{} has no custom color profile", "Preview");

    logger->set_level(spdlog::level::debug);
    logger->debug("Showing details for {} swatches", swatch_count);
}
