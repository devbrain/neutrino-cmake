# =============================================================================
# nuklearpp.cmake - lib_nuklearpp: a C++20 wrapper over Nuklear, and its toolkit
# =============================================================================
# Targets:
#   neutrino::nuklearpp     - the core: Nuklear and its C++ wrapper
#   neutrino::nuklearpp_ui  - the toolkit: menus, dialogs, keyboard focus, MDI, ...
#
# The lib_sdlpp backend is not built: the host draws Nuklear's command list
# itself and feeds it input.
# =============================================================================

include_guard(GLOBAL)

set(NEUTRINO_NUKLEARPP_VERSION "master" CACHE STRING "lib_nuklearpp version/tag")

# The neutrino:: names of lib_nuklearpp's targets, which neutrino links (lib_nuklearpp
# makes them; a build of it that doesn't gets them here)
function(_neutrino_nuklearpp_aliases)
    foreach(_target nuklearpp nuklearpp_ui)
        if(TARGET ${_target} AND NOT TARGET neutrino::${_target})
            # (an alias names the real target: an ALIAS of an ALIAS is an error)
            get_target_property(_real ${_target} ALIASED_TARGET)
            if(NOT _real)
                set(_real ${_target})
            endif()
            add_library(neutrino::${_target} ALIAS ${_real})
        endif()
    endforeach()
endfunction()

function(neutrino_fetch_nuklearpp)
    # Both targets, or neither: a lib_nuklearpp added before neutrino without its toolkit
    # (NUKLEARPP_BUILD_UI OFF) cannot serve neutrino's UI.
    if(TARGET neutrino::nuklearpp_ui OR TARGET nuklearpp_ui)
        _neutrino_nuklearpp_aliases()
        message(STATUS "[Neutrino] nuklearpp already available")
        return()
    endif()
    if(TARGET neutrino::nuklearpp OR TARGET nuklearpp)
        message(FATAL_ERROR "[Neutrino] lib_nuklearpp was added without its toolkit "
                            "(neutrino::nuklearpp_ui): build it with NUKLEARPP_BUILD_UI ON")
    endif()

    message(STATUS "[Neutrino] Fetching lib_nuklearpp...")

    include(FetchContent)

    FetchContent_Declare(nuklearpp
        GIT_REPOSITORY https://github.com/devbrain/lib_nuklearpp.git
        GIT_TAG ${NEUTRINO_NUKLEARPP_VERSION}
        GIT_SHALLOW TRUE
    )

    # The core and the toolkit only, without tests and examples, when used as a dependency
    set(NEUTRINO_NUKLEARPP_BUILD_TESTS OFF CACHE BOOL "" FORCE)
    set(NEUTRINO_NUKLEARPP_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
    set(NUKLEARPP_BUILD_SDLPP_BACKEND OFF CACHE BOOL "" FORCE)
    set(NUKLEARPP_BUILD_UI ON CACHE BOOL "" FORCE)

    FetchContent_MakeAvailable(nuklearpp)
    _neutrino_nuklearpp_aliases()
endfunction()
