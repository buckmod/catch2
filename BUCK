load(":sources.bzl", "LIBRARY_SOURCES")
load("//tests:upstream.bzl", "upstream_tests")

test_files = upstream_tests() if get_cell_name() == get_root_cell_name() else {}

http_archive(
    name = "source",
    urls = ["https://codeload.github.com/catchorg/Catch2/tar.gz/v3.16.1"],
    sha256 = "d16bd1b8b2364918bd472cb216394acb93bde6784890df0d91bccfb3f28d777d",
    strip_prefix = "Catch2-3.16.1",
    sub_targets = {
        "library": LIBRARY_SOURCES,
        "main": ["src/catch2/internal/catch_main.cpp"],
        "include": ["src"],
        "template": ["src/catch2/catch_user_config.hpp.in"],
    } | test_files,
)

# Keep the upstream capability checks and use Catch2's default reporter and width.
genrule(
    name = "config",
    out = "catch_user_config.hpp",
    cmd = r"""sed -E '
        s@^#cmakedefine ([A-Za-z0-9_]+).*@/* #undef \1 */@
        s/@CATCH_CONFIG_DEFAULT_REPORTER@/console/g
        s/@CATCH_CONFIG_CONSOLE_WIDTH@/80/g
    ' "$(location :source[template])" > "$OUT" """,
)

prebuilt_cxx_library(
    name = "includes",
    header_only = True,
    header_dirs = [":source[include]"],
)

cxx_library(
    name = "headers",
    exported_headers = {"catch2/catch_user_config.hpp": ":config"},
    exported_deps = [":includes"],
)

cxx_library(
    name = "catch2",
    srcs = [":source[library]"],
    exported_deps = [":headers"],
    visibility = ["PUBLIC"],
)

cxx_library(
    name = "catch2_main",
    srcs = [":source[main]"],
    exported_deps = [":catch2"],
    visibility = ["PUBLIC"],
)
