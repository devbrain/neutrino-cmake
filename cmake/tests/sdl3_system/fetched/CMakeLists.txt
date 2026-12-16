# Stands in for SDL's sources: the static library neutrino_fetch_SDL3() aliases.
add_library(SDL3-static STATIC stub.c)
target_compile_definitions(SDL3-static INTERFACE SDL3_FETCHED)
