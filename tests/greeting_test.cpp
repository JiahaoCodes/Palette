#include "greeting.h"

#include <gtest/gtest.h>

TEST(PrismGreetingTest, FormatsName)
{
    EXPECT_EQ(prism::make_greeting("world"), "Hello, world!");
}

TEST(PrismGreetingTest, PreservesBracesInName)
{
    EXPECT_EQ(prism::make_greeting("C++ {fmt}"), "Hello, C++ {fmt}!");
}
