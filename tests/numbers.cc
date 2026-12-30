#include <catch2/catch_test_macros.hpp>
#include <catch2/generators/catch_generators.hpp>

TEST_CASE("Multiplying by a signed unit", "[numbers]") {
    const int n = GENERATE(-3, 0, 7);
    SECTION("identity") { REQUIRE(n * 1 == n); }
    SECTION("negation") { CHECK(n * -1 == -n); }
}
