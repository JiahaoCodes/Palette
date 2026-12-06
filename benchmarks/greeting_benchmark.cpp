#include "greeting.h"

#include <benchmark/benchmark.h>

#include <cstddef>
#include <string>

static void BM_PrismMakeGreeting(benchmark::State& state)
{
    const std::string name(static_cast<std::size_t>(state.range(0)), 'x');
    for ([[maybe_unused]] auto iteration : state) {
        auto greeting = prism::make_greeting(name);
        benchmark::DoNotOptimize(greeting);
    }
}

BENCHMARK(BM_PrismMakeGreeting)->Arg(5)->Arg(64);
BENCHMARK_MAIN();
