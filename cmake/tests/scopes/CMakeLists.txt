# What the modules publish is seen by a directory that did not process them.
#
# A project that fetches neutrino-cmake with FetchContent_MakeAvailable adds
# neutrino-cmake's own CMakeLists.txt, which includes NeutrinoInit, as a
# subdirectory. The project's include(NeutrinoInit) then does nothing
# (include_guard(GLOBAL)), and its directory has only what the modules made
# visible everywhere. Here the subdirectory `first` plays neutrino-cmake.
cmake_minimum_required(VERSION 3.20)
project(neutrino_scopes_test LANGUAGES CXX)

add_subdirectory(first)
list(APPEND CMAKE_MODULE_PATH "${NEUTRINO_CMAKE_DIR}")
include(NeutrinoInit)

function(expect_defined)
    foreach(_var IN LISTS ARGN)
        if(NOT DEFINED ${_var})
            message(SEND_ERROR "${_var} is not visible outside the directory that included the modules")
        endif()
    endforeach()
endfunction()

function(expect_nonempty)
    foreach(_var IN LISTS ARGN)
        if("${${_var}}" STREQUAL "")
            message(SEND_ERROR "${_var} is empty outside the directory that included the modules")
        endif()
    endforeach()
endfunction()

expect_nonempty(
    NEUTRINO_CMAKE_VERSION
    NEUTRINO_ARCH_NAME
    NEUTRINO_HOST_TOOLS_DIR
    NEUTRINO_WARNINGS_MSVC
    NEUTRINO_WARNINGS_GNU_CLANG_CXX NEUTRINO_WARNINGS_GNU_CLANG_C
    NEUTRINO_WARNINGS_GCC_CXX NEUTRINO_WARNINGS_GCC_C
    NEUTRINO_WARNINGS_CLANG_CXX NEUTRINO_WARNINGS_CLANG_C
    NEUTRINO_WARNINGS_GNU_CLANG NEUTRINO_WARNINGS_GCC NEUTRINO_WARNINGS_CLANG
    NEUTRINO_WARNINGS_CLANG_THREAD_SAFETY
)
expect_defined(
    NEUTRINO_ARCH_X86 NEUTRINO_ARCH_X64 NEUTRINO_ARCH_ARM NEUTRINO_ARCH_ARM64 NEUTRINO_ARCH_WASM
    NEUTRINO_DEBUG_BUILD NEUTRINO_MULTI_CONFIG NEUTRINO_LTO_SUPPORTED
    NEUTRINO_SANITIZERS_AVAILABLE NEUTRINO_MSAN_AVAILABLE
    NEUTRINO_SANITIZER_COMPILE_FLAGS NEUTRINO_SANITIZER_LINK_FLAGS
)

# Warnings as errors is decided when the warnings are applied, not when the
# lists are made: the lists hold no -Werror or /WX.
foreach(_list NEUTRINO_WARNINGS_MSVC NEUTRINO_WARNINGS_GCC_CXX NEUTRINO_WARNINGS_CLANG_CXX)
    if("/WX" IN_LIST ${_list} OR "-Werror" IN_LIST ${_list})
        message(SEND_ERROR "${_list} holds warnings as errors: ${${_list}}")
    endif()
endforeach()

if(NEUTRINO_COMPILER_IS_MSVC)
    set(_flag "/W4")
    set(_error "/WX")
elseif(NEUTRINO_COMPILER_IS_GCC OR NEUTRINO_COMPILER_IS_CLANG)
    set(_flag "-Wall")
    set(_error "-Werror")
endif()

if(DEFINED _flag)
    # neutrino_target_warnings applies the full lists here
    add_library(strict STATIC probe.cc)
    neutrino_target_warnings(strict)
    get_target_property(_options strict COMPILE_OPTIONS)
    if(NOT "${_options}" MATCHES "${_flag}" OR NOT "${_options}" MATCHES "${_error}")
        message(SEND_ERROR "neutrino_target_warnings applied only: ${_options}")
    endif()

    # ... and leaves warnings as errors to the caller
    add_library(lenient STATIC probe.cc)
    set(NEUTRINO_WARNINGS_AS_ERRORS OFF)
    neutrino_target_warnings(lenient)
    get_target_property(_options lenient COMPILE_OPTIONS)
    if(NOT "${_options}" MATCHES "${_flag}" OR "${_options}" MATCHES "${_error}")
        message(SEND_ERROR "neutrino_target_warnings with warnings as errors OFF applied: ${_options}")
    endif()
endif()

# neutrino_target_sanitizers applies the enabled sanitizers here
# (configured with NEUTRINO_ENABLE_ASAN=ON)
if(NEUTRINO_ENABLE_ASAN AND NEUTRINO_SANITIZERS_AVAILABLE)
    expect_nonempty(NEUTRINO_SANITIZER_COMPILE_FLAGS)
    add_library(sanitized STATIC probe.cc)
    neutrino_target_sanitizers(sanitized)
    get_target_property(_options sanitized COMPILE_OPTIONS)
    if(NOT "${_options}" MATCHES "fsanitize=address")
        message(SEND_ERROR "neutrino_target_sanitizers applied: ${_options}")
    endif()
endif()
