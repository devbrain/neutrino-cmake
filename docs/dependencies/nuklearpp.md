# nuklearpp

C++20 wrapper over the Nuklear immediate-mode GUI, with a toolkit (menus, dialogs, keyboard focus, MDI).

## Targets

- `neutrino::nuklearpp` - the core
- `neutrino::nuklearpp_ui` - the toolkit

## Usage

```cmake
include(${NEUTRINO_CMAKE_DIR}/deps/nuklearpp.cmake)
neutrino_fetch_nuklearpp()

target_link_libraries(myapp PRIVATE neutrino::nuklearpp_ui)
```

## Version

```cmake
set(NEUTRINO_NUKLEARPP_VERSION "master" CACHE STRING "")
```

## Notes

- The lib_sdlpp backend is not built: the host draws Nuklear's command list and feeds it input
- Tests and examples disabled when used as dependency
- A lib_nuklearpp the project added before must have its toolkit (`NUKLEARPP_BUILD_UI ON`); the recipe uses it,
  and gives its targets the `neutrino::` names if they lack them
- Part of the Neutrino ecosystem

## Links

- [lib_nuklearpp GitHub](https://github.com/devbrain/lib_nuklearpp)
