#include "greeting.h"

#include <gtest/gtest.h>

TEST(GreetingTest, FormatsName)
{
    EXPECT_EQ(make_greeting("world"), "Hello, world!");
}

TEST(GreetingTest, PreservesBracesInName)
{
    EXPECT_EQ(make_greeting("C++ {fmt}"), "Hello, C++ {fmt}!");
}
