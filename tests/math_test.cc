#include <catch2/catch_test_macros.hpp>

import math;

TEST_CASE("Squares have the same value for either sign", "[math]") {
    REQUIRE(square(-7) == 49);
    CHECK(square(7) == square(-7));
}
