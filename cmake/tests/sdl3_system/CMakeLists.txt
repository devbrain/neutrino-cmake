cmake_minimum_required(VERSION 3.20)
project(neutrino_sdl3_system_test LANGUAGES C)

# A system SDL3 of SYSTEM_SDL3_VERSION is used if it is 3.4.22 or newer, and
# passed over for the fetch otherwise. The fetch is a stand-in source tree, so
# nothing is downloaded. EXPECT says which: system or fetched.
if(NOT DEFINED SYSTEM_SDL3_VERSION OR NOT DEFINED EXPECT)
    message(FATAL_ERROR "set SYSTEM_SDL3_VERSION and EXPECT (system or fetched)")
endif()

list(APPEND CMAKE_MODULE_PATH "${NEUTRINO_CMAKE_DIR}")
include(NeutrinoInit)
include(CMakePackageConfigHelpers)

# The system package: its config marks its target; its version file is SDL's
# (any newer version is compatible).
set(_package "${CMAKE_BINARY_DIR}/system-sdl3")
file(WRITE "${_package}/SDL3Config.cmake"
    "add_library(SDL3::SDL3 INTERFACE IMPORTED)\n"
    "set_property(TARGET SDL3::SDL3 PROPERTY INTERFACE_COMPILE_DEFINITIONS SDL3_FROM_SYSTEM)\n")
write_basic_package_version_file("${_package}/SDL3ConfigVersion.cmake"
    VERSION ${SYSTEM_SDL3_VERSION}
    COMPATIBILITY AnyNewerVersion)
set(SDL3_DIR "${_package}" CACHE PATH "" FORCE)
set(FETCHCONTENT_SOURCE_DIR_SDL3 "${CMAKE_CURRENT_SOURCE_DIR}/fetched" CACHE PATH "" FORCE)

include(${NEUTRINO_CMAKE_DIR}/deps/SDL3.cmake)
neutrino_fetch_SDL3()

get_target_property(_definitions SDL3::SDL3 INTERFACE_COMPILE_DEFINITIONS)
if(_definitions STREQUAL "SDL3_FROM_SYSTEM")
    set(_used system)
elseif(_definitions STREQUAL "SDL3_FETCHED")
    set(_used fetched)
else()
    message(FATAL_ERROR "SDL3::SDL3 is neither the system package nor the fetch: ${_definitions}")
endif()
if(NOT _used STREQUAL EXPECT)
    message(FATAL_ERROR "a system SDL3 ${SYSTEM_SDL3_VERSION}: ${_used} used, ${EXPECT} expected")
endif()
message(STATUS "a system SDL3 ${SYSTEM_SDL3_VERSION}: ${_used} used, as expected")
