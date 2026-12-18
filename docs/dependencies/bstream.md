# lib_bstream

```cmake
include("${NEUTRINO_CMAKE_DIR}/deps/bstream.cmake")
neutrino_fetch_bstream()
target_link_libraries(myapp PRIVATE neutrino::bstream)
```

The header-only C++20 library supplies span readers, binary writers and incremental
bit readers. A parent may provide the target or override the pinned Git revision
with `NEUTRINO_BSTREAM_VERSION`. For local development, configure with
`-DFETCHCONTENT_SOURCE_DIR_BSTREAM=/absolute/path/to/lib_bstream`.
Boost.PFR reflection defaults to off in this recipe. Set `BSTREAM_WITH_BOOST_PFR`
before the first fetch to opt in.
