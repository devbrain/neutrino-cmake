# =============================================================================
# NeutrinoWarnings.cmake
# =============================================================================
# Strict compiler warning flags for the Neutrino ecosystem.
# Provides consistent, high-quality warning configurations across
# MSVC, GCC, and Clang compilers.
# =============================================================================

include_guard(GLOBAL)

# -----------------------------------------------------------------------------
# Global Warning Option
# -----------------------------------------------------------------------------

option(NEUTRINO_WARNINGS_AS_ERRORS
    "Treat compiler warnings as errors"
    ON
)

# -----------------------------------------------------------------------------
# Warning Flag Definitions
# -----------------------------------------------------------------------------
# The lists are cached (INTERNAL) so that every directory sees them: this file
# is processed once per configure (include_guard(GLOBAL)), by whichever
# directory includes it first, and a plain variable would exist only in that
# directory and the ones below it. neutrino_target_warnings() reads the lists
# from its caller's scope.

# MSVC warnings
set(NEUTRINO_WARNINGS_MSVC
    /W4                 # Warning level 4 (very strict)
    /permissive-        # Strict standards conformance
    /w14242             # 'identifier': conversion, possible loss of data
    /w14254             # 'operator': conversion, possible loss of data
    /w14263             # Member function does not override base class virtual
    /w14265             # Class has virtual functions, but destructor is not virtual
    /w14287             # 'operator': unsigned/negative constant mismatch
    /we4289             # Nonstandard extension: loop control variable used outside loop
    /w14296             # 'operator': expression is always 'boolean_value'
    /w14311             # 'variable': pointer truncation
    /w14545             # Expression before comma evaluates to function missing argument list
    /w14546             # Function call before comma missing argument list
    /w14547             # 'operator': operator before comma has no effect
    /w14549             # 'operator': operator before comma has no effect
    /w14555             # Expression has no effect
    /w14619             # Pragma warning: no warning number 'number'
    /w14640             # Thread unsafe static member initialization
    /w14826             # Conversion is sign-extended
    /w14905             # Wide string literal cast to 'LPSTR'
    /w14906             # String literal cast to 'LPWSTR'
    /w14928             # Illegal copy-initialization
    /wd4251             # Disable DLL interface warning for STL types
    /wd5285             # doctest specializes std::tuple (N5014); third-party header, not ours
    CACHE INTERNAL "MSVC warning flags"
)

# GCC and Clang common warnings (C++ compatible)
set(NEUTRINO_WARNINGS_GNU_CLANG_CXX
    -Wall                       # Enable most warnings
    -Wextra                     # Enable extra warnings
    -Wpedantic                  # Strict ISO C++ compliance
    -Wshadow                    # Warn when variable shadows another
    -Wnon-virtual-dtor          # Non-virtual destructor in class with virtual functions
    -Wold-style-cast            # Warn on C-style casts
    -Wcast-align                # Potential alignment issues
    -Wunused                    # Unused entities
    -Woverloaded-virtual        # Function hides virtual from base class
    -Wconversion                # Implicit conversions that may alter value
    -Wsign-conversion           # Sign conversions
    # -Wnull-dereference - Disabled: generates false positives with GCC 13+ STL code
    -Wdouble-promotion          # Float implicitly promoted to double
    -Wformat=2                  # Format string issues
    -Wimplicit-fallthrough      # Fallthrough in switch without annotation
    -Wmisleading-indentation    # Indentation implies blocks that don't exist
    CACHE INTERNAL "GCC and Clang C++ warning flags"
)

# GCC and Clang common warnings (C compatible - no C++-only flags)
set(NEUTRINO_WARNINGS_GNU_CLANG_C
    -Wall
    -Wextra
    -Wpedantic
    -Wshadow
    -Wcast-align
    -Wunused
    -Wconversion
    -Wsign-conversion
    -Wdouble-promotion
    -Wformat=2
    -Wimplicit-fallthrough
    -Wmisleading-indentation
    CACHE INTERNAL "GCC and Clang C warning flags"
)

# GCC-specific warnings (C++)
set(NEUTRINO_WARNINGS_GCC_CXX
    ${NEUTRINO_WARNINGS_GNU_CLANG_CXX}
    -Wduplicated-cond           # Duplicated conditions in if-else chains
    -Wduplicated-branches       # Duplicated branches in if-else chains
    -Wlogical-op                # Suspicious uses of logical operators
    -Wuseless-cast              # Useless casts
    -Wsuggest-override          # Suggest override for virtual functions
    CACHE INTERNAL "GCC C++ warning flags"
)

# GCC-specific warnings (C)
set(NEUTRINO_WARNINGS_GCC_C
    ${NEUTRINO_WARNINGS_GNU_CLANG_C}
    -Wduplicated-cond
    -Wduplicated-branches
    -Wlogical-op
    CACHE INTERNAL "GCC C warning flags"
)

# Clang-specific warnings (C++)
set(NEUTRINO_WARNINGS_CLANG_CXX
    ${NEUTRINO_WARNINGS_GNU_CLANG_CXX}
    -Wmost                      # Enable most warnings
    -Wno-c++98-compat           # Don't warn about C++98 incompatibility
    -Wno-c++98-compat-pedantic  # Don't warn about C++98 incompatibility (pedantic)
    CACHE INTERNAL "Clang C++ warning flags"
)

# Clang-specific warnings (C)
set(NEUTRINO_WARNINGS_CLANG_C
    ${NEUTRINO_WARNINGS_GNU_CLANG_C}
    -Wmost
    CACHE INTERNAL "Clang C warning flags"
)

# Legacy variable names for compatibility
set(NEUTRINO_WARNINGS_GNU_CLANG ${NEUTRINO_WARNINGS_GNU_CLANG_CXX} CACHE INTERNAL "GCC and Clang C++ warning flags")
set(NEUTRINO_WARNINGS_GCC ${NEUTRINO_WARNINGS_GCC_CXX} CACHE INTERNAL "GCC C++ warning flags")
set(NEUTRINO_WARNINGS_CLANG ${NEUTRINO_WARNINGS_CLANG_CXX} CACHE INTERNAL "Clang C++ warning flags")

# Clang with thread safety analysis
set(NEUTRINO_WARNINGS_CLANG_THREAD_SAFETY
    -Wthread-safety             # Thread safety analysis
    CACHE INTERNAL "Clang thread safety analysis flags"
)

# -----------------------------------------------------------------------------
# Warning Application Functions
# -----------------------------------------------------------------------------

#[=============================================================================[
neutrino_target_warnings(<target> [PRIVATE|PUBLIC|INTERFACE])

Apply standard Neutrino warning flags to a target.
Visibility defaults to PRIVATE for compiled libraries, INTERFACE for header-only.

Warning flags are applied per-language (C vs C++) to avoid invalid flag errors.
The NEUTRINO_WARNINGS_AS_ERRORS option is checked at call time, allowing
dependencies to disable it before being fetched.
#]=============================================================================]
function(neutrino_target_warnings TARGET)
    # Parse visibility argument
    set(_visibility "")
    if(ARGC GREATER 1)
        set(_visibility ${ARGV1})
    endif()

    # Auto-detect visibility if not specified
    if(NOT _visibility)
        get_target_property(_type ${TARGET} TYPE)
        if(_type STREQUAL "INTERFACE_LIBRARY")
            set(_visibility INTERFACE)
        else()
            set(_visibility PRIVATE)
        endif()
    endif()

    # Build warning lists with current NEUTRINO_WARNINGS_AS_ERRORS setting
    if(NEUTRINO_COMPILER_IS_MSVC)
        set(_warnings_cxx ${NEUTRINO_WARNINGS_MSVC})
        set(_warnings_c ${NEUTRINO_WARNINGS_MSVC})
    elseif(NEUTRINO_COMPILER_IS_GCC)
        set(_warnings_cxx ${NEUTRINO_WARNINGS_GCC_CXX})
        set(_warnings_c ${NEUTRINO_WARNINGS_GCC_C})
    elseif(NEUTRINO_COMPILER_IS_CLANG)
        set(_warnings_cxx ${NEUTRINO_WARNINGS_CLANG_CXX})
        set(_warnings_c ${NEUTRINO_WARNINGS_CLANG_C})
    else()
        return()
    endif()

    # Add -Werror if warnings as errors is currently enabled
    if(NEUTRINO_WARNINGS_AS_ERRORS)
        if(NEUTRINO_COMPILER_IS_MSVC)
            list(APPEND _warnings_cxx /WX)
            list(APPEND _warnings_c /WX)
        else()
            list(APPEND _warnings_cxx -Werror)
            list(APPEND _warnings_c -Werror)
        endif()
    endif()

    # Apply language-specific warnings using generator expressions
    target_compile_options(${TARGET} ${_visibility}
        $<$<COMPILE_LANGUAGE:CXX>:${_warnings_cxx}>
        $<$<COMPILE_LANGUAGE:C>:${_warnings_c}>
    )
endfunction()

#[=============================================================================[
neutrino_target_thread_safety(<target>)

Enable Clang's thread safety analysis for a target.
Has no effect on non-Clang compilers.
#]=============================================================================]
function(neutrino_target_thread_safety TARGET)
    if(NEUTRINO_COMPILER_IS_CLANG AND NOT NEUTRINO_COMPILER_IS_APPLECLANG)
        get_target_property(_type ${TARGET} TYPE)
        if(_type STREQUAL "INTERFACE_LIBRARY")
            target_compile_options(${TARGET} INTERFACE ${NEUTRINO_WARNINGS_CLANG_THREAD_SAFETY})
        else()
            target_compile_options(${TARGET} PRIVATE ${NEUTRINO_WARNINGS_CLANG_THREAD_SAFETY})
        endif()
    endif()
endfunction()

#[=============================================================================[
neutrino_suppress_warnings(<target>)

Suppress warnings for a target (useful for third-party code).
Makes the target a SYSTEM include to suppress warnings in headers.
#]=============================================================================]
function(neutrino_suppress_warnings TARGET)
    get_target_property(_type ${TARGET} TYPE)
    get_target_property(_imported ${TARGET} IMPORTED)

    # IMPORTED targets (e.g. a host-built `ds` exposed during cross
    # compilation) and INTERFACE libraries can only have INTERFACE
    # properties set on them — target_compile_options(... PRIVATE)
    # would error with "may only set INTERFACE properties on IMPORTED
    # targets". They also have no sources we compile, so suppressing
    # warnings on them only matters for headers they expose.
    if(_type STREQUAL "INTERFACE_LIBRARY" OR _imported)
        get_target_property(_includes ${TARGET} INTERFACE_INCLUDE_DIRECTORIES)
        if(_includes)
            set_target_properties(${TARGET} PROPERTIES
                INTERFACE_SYSTEM_INCLUDE_DIRECTORIES "${_includes}"
            )
        endif()
    else()
        # For compiled libraries, disable warnings and mark includes as SYSTEM
        if(NEUTRINO_COMPILER_IS_MSVC)
            target_compile_options(${TARGET} PRIVATE /W0)
        else()
            target_compile_options(${TARGET} PRIVATE -w)
        endif()
        get_target_property(_includes ${TARGET} INTERFACE_INCLUDE_DIRECTORIES)
        if(_includes)
            set_target_properties(${TARGET} PROPERTIES
                INTERFACE_SYSTEM_INCLUDE_DIRECTORIES "${_includes}"
            )
        endif()
    endif()
endfunction()

#[=============================================================================[
neutrino_target_disable_specific_warnings(<target> <warning>...)

Disable specific warnings for a target.

Example:
    neutrino_target_disable_specific_warnings(mylib
        4251  # MSVC: DLL interface warning
        sign-conversion  # GCC/Clang
    )
#]=============================================================================]
function(neutrino_target_disable_specific_warnings TARGET)
    foreach(_warning ${ARGN})
        if(NEUTRINO_COMPILER_IS_MSVC)
            # MSVC uses /wdXXXX format
            if(_warning MATCHES "^[0-9]+$")
                target_compile_options(${TARGET} PRIVATE /wd${_warning})
            endif()
        else()
            # GCC/Clang use -Wno-<warning> format
            if(NOT _warning MATCHES "^[0-9]+$")
                target_compile_options(${TARGET} PRIVATE -Wno-${_warning})
            endif()
        endif()
    endforeach()
endfunction()
