# Catch2 for Buckmod

Use [Catch2 3.16.1](https://github.com/catchorg/Catch2/releases/tag/v3.16.1)
in a Linux Buck2 project. The package downloads the verified upstream source
archive. Buck2 compiles the library with your project's C++ toolchain and
generates `catch2/catch_user_config.hpp` from the upstream template using
the default console reporter and width.

## Add a test

Add Catch2 from the official Registry in a
[Buck2 C++ Starter](https://github.com/buckmod/buck2-cpp-starter) workspace.
Use `--dev` to keep Catch2 local to the project running the tests.

```sh
./buckmod add buckmod/catch2@3.16.1.1 --dev --yes
./buck2 mod check
```

To try a local checkout in `vendor/catch2`, use
`./buckmod add buckmod/catch2 --dev --path vendor/catch2 --yes` instead.

Choose one dependency per executable. These names follow the
[upstream Bazel targets](https://github.com/catchorg/Catch2/blob/v3.16.1/BUILD.bazel).

| Buck2 target | CMake equivalent | Entry point |
| --- | --- | --- |
| `catch2//:catch2_main` | `Catch2::Catch2WithMain` | Catch2 supplies `main`. |
| `catch2//:catch2` | `Catch2::Catch2` | Your code runs [a custom session](tests/main.cc). |

Save the following target in `tests/BUCK`, put [numbers.cc](tests/numbers.cc)
next to it and run `./buck2 test //tests:numbers`.

```python
cxx_test(
    name = "numbers",
    srcs = ["numbers.cc"],
    deps = ["catch2//:catch2_main"],
)
```

For a test that imports the Starter's `math` module, compile
[math_test.cc](tests/math_test.cc) with `cxx_module_binary` and register the
executable with `sh_test`. Keep the Catch2 macros in the test translation unit.

```python
cxx_module_binary(
    name = "math_test",
    srcs = ["math_test.cc"],
    deps = ["//math:math", "catch2//:catch2_main"],
)

sh_test(name = "module", test = ":math_test")
```

Catch2 registers test cases during static initialization. When test sources
live in a static library, the linker can drop archive members that only
register tests. Set `link_whole = True` on that library as shown in
[the consumer targets](tests/consumer.BUCK).

## Verify the adapter

Use Linux with DotSlash, Python 3, GNU ar, sed and the development packages
for Clang with libc++ or GCC with libstdc++. The root workspace declares
the upstream tests. The standalone toolchain defaults to Clang.

```sh
./buck2 mod check
./buck2 test //:SelfTest -c cxx.compiler=clang
./buck2 test //:SelfTest -c cxx.compiler=gcc
```

To verify output, exit codes and framework configurations, install CMake,
CTest, Ninja and `cmp`. Buck2 builds the executables, including separate
framework builds for tests that change compile-time options. The
[CTest driver](tests/ctest.sh) configures the upstream test definitions in
a temporary directory, compares the generated configuration headers and
runs the upstream checks against the Buck2 binaries.

```sh
./buck2 test //:upstream -c cxx.compiler=clang
./buck2 test //:upstream -c cxx.compiler=gcc
```

The consumer checks require Git, Copier 9.19.3 and the Starter's C++ module
tools. They exercise static and shared linking, module imports and
registration from a static archive.

```sh
tests/consumer.sh clang
tests/consumer.sh gcc
```

## Update Catch2

Update the URL, archive SHA-256 and prefix in [BUCK](BUCK). Regenerate
[sources.bzl](sources.bzl) from the pinned archive. Review changes to
the source groups and compile options alongside the upstream test definitions.
Append a packaging revision starting at 1 to the upstream version in
[MODULE.bzl](MODULE.bzl) and regenerate the lock.

```sh
source_dir=$(./buck2 build //:source --show-full-simple-output)
python3 tools/generate.py "$source_dir"
python3 tools/generate.py --check "$source_dir"
./buck2 mod resolve
```
