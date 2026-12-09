# expected

std::expected backport (tl::expected), the fallback behind `failsafe::expected`.

## Target

`tl::expected`, a header-only `INTERFACE` target. Its header is a system include.

## Who uses it

failsafe, and only failsafe. `<failsafe/expected.hh>` makes `failsafe::expected`
`std::expected` when the standard library has it (C++23), and `tl::expected`
otherwise. failsafe fetches tl::expected and links it, so every library that links
failsafe has it.

Libraries do not link `tl::expected` or include `<tl/expected.hpp>`. They use
`failsafe::expected`, usually through an alias header of their own:

```cpp
// mylib/expected.hh
#pragma once
#include <failsafe/expected.hh>

namespace mylib {
    template<typename T, typename E = failsafe::error_type>
    using expected = failsafe::expected<T, E>;
    using failsafe::make_unexpected;
}
```

```cpp
mylib::expected<int, std::string> parse_int(const std::string& s) {
    try {
        return std::stoi(s);
    } catch (...) {
        return mylib::make_unexpected("Invalid integer: " + s);
    }
}
```

## Version

```cmake
set(NEUTRINO_EXPECTED_VERSION "1.1.0" CACHE STRING "")
```

## Notes

- Only the header is used: expected's own `CMakeLists.txt` is not run. It calls
  `include(CTest)`, which would add the CTest dashboard targets (`Nightly*`,
  `Experimental*`, `Continuous*`) and `BUILD_TESTING=ON` to every project, and it
  installs a package of its own.
- A project that installs `tl::expected` in its own export set (failsafe) installs
  `include/tl/expected.hpp` with it.

## Links

- [expected GitHub](https://github.com/TartanLlama/expected)
