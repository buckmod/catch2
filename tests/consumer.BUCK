[
    cxx_test(
        name = lib + "-" + style,
        srcs = ["numbers.cc"] + (["main.cc"] if lib == "catch2" else []),
        deps = ["catch2//:" + lib],
        link_style = style,
    )
    for lib in ["catch2", "catch2_main"]
    for style in ["static", "shared"]
]

cxx_module_binary(
    name = "math_test",
    srcs = ["math_test.cc"],
    deps = [
        "//math:math",
        "catch2//:catch2_main",
    ],
)

sh_test(
    name = "module",
    test = ":math_test",
)

# Test registration alone creates no reference to an archive member.
cxx_library(
    name = "cases",
    srcs = ["numbers.cc"],
    deps = ["catch2//:catch2"],
    link_whole = True,
)

cxx_test(
    name = "archived",
    srcs = ["main.cc"],
    deps = [":cases", "catch2//:catch2"],
    link_style = "static",
)
