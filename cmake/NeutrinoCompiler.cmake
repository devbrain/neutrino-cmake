# =============================================================================
# NeutrinoCompiler.cmake
# =============================================================================
# Compiler detection, platform identification, and feature flags for the
# Neutrino ecosystem.
# =============================================================================

include_guard(GLOBAL)

# -----------------------------------------------------------------------------
# Compiler Identification
# -----------------------------------------------------------------------------

# Use CACHE INTERNAL to make variables available across FetchContent boundaries
if(NOT DEFINED CACHE{NEUTRINO_COMPILER_IS_MSVC})
    set(NEUTRINO_COMPILER_IS_MSVC OFF CACHE INTERNAL "")
    set(NEUTRINO_COMPILER_IS_GCC OFF CACHE INTERNAL "")
    set(NEUTRINO_COMPILER_IS_CLANG OFF CACHE INTERNAL "")
    set(NEUTRINO_COMPILER_IS_APPLECLANG OFF CACHE INTERNAL "")
    set(NEUTRINO_COMPILER_IS_INTEL OFF CACHE INTERNAL "")

    if(MSVC)
        set(NEUTRINO_COMPILER_IS_MSVC ON CACHE INTERNAL "")
        set(NEUTRINO_COMPILER_NAME "MSVC" CACHE INTERNAL "")
    elseif(CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
        set(NEUTRINO_COMPILER_IS_GCC ON CACHE INTERNAL "")
        set(NEUTRINO_COMPILER_NAME "GCC" CACHE INTERNAL "")
    elseif(CMAKE_CXX_COMPILER_ID STREQUAL "AppleClang")
        set(NEUTRINO_COMPILER_IS_APPLECLANG ON CACHE INTERNAL "")
        set(NEUTRINO_COMPILER_IS_CLANG ON CACHE INTERNAL "")
        set(NEUTRINO_COMPILER_NAME "AppleClang" CACHE INTERNAL "")
    elseif(CMAKE_CXX_COMPILER_ID MATCHES "Clang")
        set(NEUTRINO_COMPILER_IS_CLANG ON CACHE INTERNAL "")
        set(NEUTRINO_COMPILER_NAME "Clang" CACHE INTERNAL "")
    elseif(CMAKE_CXX_COMPILER_ID MATCHES "Intel")
        set(NEUTRINO_COMPILER_IS_INTEL ON CACHE INTERNAL "")
        set(NEUTRINO_COMPILER_NAME "Intel" CACHE INTERNAL "")
    else()
        set(NEUTRINO_COMPILER_NAME "${CMAKE_CXX_COMPILER_ID}" CACHE INTERNAL "")
    endif()

    # Compiler version
    set(NEUTRINO_COMPILER_VERSION "${CMAKE_CXX_COMPILER_VERSION}" CACHE INTERNAL "")
endif()

# -----------------------------------------------------------------------------
# Platform Identification
# -----------------------------------------------------------------------------

set(NEUTRINO_PLATFORM_WINDOWS OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_LINUX OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_MACOS OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_IOS OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_ANDROID OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_EMSCRIPTEN OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_MOBILE OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_WEB OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_DESKTOP OFF CACHE INTERNAL "")
set(NEUTRINO_PLATFORM_UNIX OFF CACHE INTERNAL "")
set(NEUTRINO_CROSS_COMPILING OFF CACHE INTERNAL "")

if(EMSCRIPTEN)
    set(NEUTRINO_PLATFORM_EMSCRIPTEN ON CACHE INTERNAL "")
    set(NEUTRINO_PLATFORM_WEB ON CACHE INTERNAL "")
    set(NEUTRINO_PLATFORM_NAME "Emscripten" CACHE INTERNAL "")
elseif(WIN32)
    set(NEUTRINO_PLATFORM_WINDOWS ON CACHE INTERNAL "")
    set(NEUTRINO_PLATFORM_NAME "Windows" CACHE INTERNAL "")
elseif(APPLE)
    if(IOS)
        set(NEUTRINO_PLATFORM_IOS ON CACHE INTERNAL "")
        set(NEUTRINO_PLATFORM_MOBILE ON CACHE INTERNAL "")
        set(NEUTRINO_PLATFORM_NAME "iOS" CACHE INTERNAL "")
    else()
        set(NEUTRINO_PLATFORM_MACOS ON CACHE INTERNAL "")
        set(NEUTRINO_PLATFORM_NAME "macOS" CACHE INTERNAL "")
    endif()
elseif(ANDROID)
    set(NEUTRINO_PLATFORM_ANDROID ON CACHE INTERNAL "")
    set(NEUTRINO_PLATFORM_MOBILE ON CACHE INTERNAL "")
    set(NEUTRINO_PLATFORM_NAME "Android" CACHE INTERNAL "")
elseif(UNIX)
    set(NEUTRINO_PLATFORM_LINUX ON CACHE INTERNAL "")
    set(NEUTRINO_PLATFORM_UNIX ON CACHE INTERNAL "")
    set(NEUTRINO_PLATFORM_NAME "Linux" CACHE INTERNAL "")
else()
    set(NEUTRINO_PLATFORM_NAME "Unknown" CACHE INTERNAL "")
endif()

# Unix-like platforms (Linux, macOS, but not Emscripten for some purposes)
if(UNIX AND NOT EMSCRIPTEN)
    set(NEUTRINO_PLATFORM_UNIX ON CACHE INTERNAL "")
endif()

# Desktop platforms detection
if(NEUTRINO_PLATFORM_WINDOWS OR NEUTRINO_PLATFORM_LINUX OR NEUTRINO_PLATFORM_MACOS)
    set(NEUTRINO_PLATFORM_DESKTOP ON CACHE INTERNAL "")
endif()

# Cross-compilation detection
if(CMAKE_CROSSCOMPILING OR NEUTRINO_PLATFORM_MOBILE OR NEUTRINO_PLATFORM_WEB)
    set(NEUTRINO_CROSS_COMPILING ON CACHE INTERNAL "")
endif()

# -----------------------------------------------------------------------------
# Architecture Detection
# -----------------------------------------------------------------------------
# Like everything this file detects, the results are cached (INTERNAL) so that
# every directory sees them: the file is processed once per configure
# (include_guard(GLOBAL)), by whichever directory includes it first, and a plain
# variable would exist only in that directory and the ones below it.

set(NEUTRINO_ARCH_X86 OFF CACHE INTERNAL "")
set(NEUTRINO_ARCH_X64 OFF CACHE INTERNAL "")
set(NEUTRINO_ARCH_ARM OFF CACHE INTERNAL "")
set(NEUTRINO_ARCH_ARM64 OFF CACHE INTERNAL "")
set(NEUTRINO_ARCH_WASM OFF CACHE INTERNAL "")

if(NEUTRINO_PLATFORM_EMSCRIPTEN)
    set(NEUTRINO_ARCH_WASM ON CACHE INTERNAL "")
    set(NEUTRINO_ARCH_NAME "WebAssembly" CACHE INTERNAL "")
elseif(CMAKE_SIZEOF_VOID_P EQUAL 8)
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "aarch64|ARM64|arm64")
        set(NEUTRINO_ARCH_ARM64 ON CACHE INTERNAL "")
        set(NEUTRINO_ARCH_NAME "ARM64" CACHE INTERNAL "")
    else()
        set(NEUTRINO_ARCH_X64 ON CACHE INTERNAL "")
        set(NEUTRINO_ARCH_NAME "x86_64" CACHE INTERNAL "")
    endif()
elseif(CMAKE_SIZEOF_VOID_P EQUAL 4)
    if(CMAKE_SYSTEM_PROCESSOR MATCHES "arm|ARM")
        set(NEUTRINO_ARCH_ARM ON CACHE INTERNAL "")
        set(NEUTRINO_ARCH_NAME "ARM" CACHE INTERNAL "")
    else()
        set(NEUTRINO_ARCH_X86 ON CACHE INTERNAL "")
        set(NEUTRINO_ARCH_NAME "x86" CACHE INTERNAL "")
    endif()
else()
    set(NEUTRINO_ARCH_NAME "Unknown" CACHE INTERNAL "")
endif()

# -----------------------------------------------------------------------------
# MSVC Runtime Library Configuration
# -----------------------------------------------------------------------------
# Ensures consistent CRT linkage across all targets, including FetchContent
# dependencies. This prevents crashes and linker errors from mixing /MD and /MT.
#
# Options:
#   NEUTRINO_MSVC_RUNTIME_DYNAMIC (default ON) - Use /MD (DLL runtime)
#   When OFF, uses /MT (static runtime)
#
# The actual flag (/MD vs /MDd, /MT vs /MTd) is determined automatically
# based on build configuration (Release vs Debug).
# -----------------------------------------------------------------------------

if(NEUTRINO_COMPILER_IS_MSVC)
    option(NEUTRINO_MSVC_RUNTIME_DYNAMIC "Use dynamic CRT (/MD) instead of static (/MT)" ON)

    if(NEUTRINO_MSVC_RUNTIME_DYNAMIC)
        set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>DLL" CACHE STRING
            "MSVC runtime library" FORCE)
    else()
        set(CMAKE_MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>" CACHE STRING
            "MSVC runtime library" FORCE)
    endif()

    message(STATUS "[Neutrino] MSVC Runtime: ${CMAKE_MSVC_RUNTIME_LIBRARY}")
endif()

# -----------------------------------------------------------------------------
# Build Type Helpers
# -----------------------------------------------------------------------------

# Detect if this is a debug build
set(NEUTRINO_DEBUG_BUILD OFF CACHE INTERNAL "")
if(CMAKE_BUILD_TYPE MATCHES "Debug" OR CMAKE_BUILD_TYPE STREQUAL "")
    set(NEUTRINO_DEBUG_BUILD ON CACHE INTERNAL "")
endif()

# Multi-config generator detection (Visual Studio, Ninja Multi-Config, Xcode)
set(NEUTRINO_MULTI_CONFIG OFF CACHE INTERNAL "")
get_property(_is_multi_config GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(_is_multi_config)
    set(NEUTRINO_MULTI_CONFIG ON CACHE INTERNAL "")
endif()
unset(_is_multi_config)

# -----------------------------------------------------------------------------
# Compiler Feature Detection
# -----------------------------------------------------------------------------

# Check for specific compiler features we might need
include(CheckCXXCompilerFlag)

# LTO (Link Time Optimization) support
set(_lto_supported OFF)
if(NOT NEUTRINO_PLATFORM_EMSCRIPTEN)
    include(CheckIPOSupported OPTIONAL RESULT_VARIABLE _ipo_module_found)
    if(_ipo_module_found)
        check_ipo_supported(RESULT _lto_supported LANGUAGES CXX)
    endif()
    unset(_ipo_module_found)
endif()
set(NEUTRINO_LTO_SUPPORTED ${_lto_supported} CACHE INTERNAL "")
unset(_lto_supported)

# -----------------------------------------------------------------------------
# Utility Functions
# -----------------------------------------------------------------------------

#[=============================================================================[
neutrino_target_compile_features(<target> <feature>...)

Add compile features to a target with appropriate visibility based on
target type (INTERFACE for header-only, PRIVATE for compiled).
#]=============================================================================]
function(neutrino_target_compile_features TARGET)
    get_target_property(_type ${TARGET} TYPE)
    if(_type STREQUAL "INTERFACE_LIBRARY")
        target_compile_features(${TARGET} INTERFACE ${ARGN})
    else()
        target_compile_features(${TARGET} PUBLIC ${ARGN})
    endif()
endfunction()

#[=============================================================================[
neutrino_enable_lto(<target>)

Enable Link Time Optimization for a target if supported.
#]=============================================================================]
function(neutrino_enable_lto TARGET)
    if(NEUTRINO_LTO_SUPPORTED)
        set_target_properties(${TARGET} PROPERTIES
            INTERPROCEDURAL_OPTIMIZATION ON
        )
    endif()
endfunction()

# -----------------------------------------------------------------------------
# Status Output
# -----------------------------------------------------------------------------

message(STATUS "[Neutrino] Compiler: ${NEUTRINO_COMPILER_NAME} ${NEUTRINO_COMPILER_VERSION}")
message(STATUS "[Neutrino] Platform: ${NEUTRINO_PLATFORM_NAME} (${NEUTRINO_ARCH_NAME})")
if(NEUTRINO_CROSS_COMPILING)
    message(STATUS "[Neutrino] Cross-compiling: YES")
endif()
