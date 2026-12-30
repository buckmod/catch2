"""Build Catch2's tests with the same compiler and library as the consumer."""

load("//:sources.bzl", "EXTRA_TESTS", "SELF_TEST_SOURCES")

def upstream_tests():
    """Return the additional files needed when testing this checkout."""
    files = {
        "self": SELF_TEST_SOURCES,
        "self_headers": ["tests/SelfTest"],
        "extras": ["extras"],
    }
    for name in ["self_headers", "extras"]:
        native.prebuilt_cxx_library(
            name = name,
            header_only = True,
            header_dirs = [":source[{}]".format(name)],
        )
    native.cxx_test(
        name = "SelfTest",
        srcs = [":source[self]"],
        # The upstream reporter baselines use paths relative to the source archive.
        compiler_flags = ["-ffile-prefix-map=$(location :source)/="],
        deps = [":catch2_main", ":self_headers"],
    )
    for name, (mode, sources, flags) in EXTRA_TESTS.items():
        files[name] = sources
        srcs = [":source[{}]".format(name)]
        deps = [":catch2_main"]
        if mode == "variant":
            # These flags affect the framework and the test translation unit.
            srcs += [":source[library]", ":source[main]"]
            deps = [":headers"]
        elif mode == "amalgamated":
            deps = [":extras"]
        native.cxx_binary(
            name = name,
            srcs = srcs,
            deps = deps,
            compiler_flags = flags,
        )

    native.sh_test(
        name = "upstream",
        test = "tests/ctest.sh",
        args = [
            "$(location :source)",
            "$(location :config)",
            "$(location :SelfTest)",
        ] + ["$(location :{})".format(name) for name in EXTRA_TESTS],
    )
    return files
