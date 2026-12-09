# =============================================================================
# expected.cmake - std::expected backport (tl::expected)
# =============================================================================
# Target: tl::expected
#
# failsafe's dependency: failsafe/expected.hh resolves failsafe::expected to
# std::expected when the standard library has it, and to tl::expected
# otherwise. Libraries use failsafe::expected (through their own alias
# header), never tl::expected directly.
#
# Only the header is used, so expected's own CMakeLists.txt is not run: it
# calls include(CTest), which adds the CTest dashboard targets (Nightly*,
# Experimental*, Continuous*) and BUILD_TESTING=ON to every project that
# fetches it, and it installs a package of its own. The target is declared
# here instead; a project that installs tl::expected in its own export set
# installs include/tl/expected.hpp as well.
# =============================================================================

include_guard(GLOBAL)

set(NEUTRINO_EXPECTED_VERSION "1.1.0" CACHE STRING "tl::expected version")

function(neutrino_fetch_expected)
    if(TARGET tl::expected)
        message(STATUS "[Neutrino] tl::expected already available")
        return()
    endif()

    message(STATUS "[Neutrino] Fetching tl::expected ${NEUTRINO_EXPECTED_VERSION}...")

    include(FetchContent)
    include(GNUInstallDirs)

    FetchContent_Declare(expected
        GIT_REPOSITORY https://github.com/TartanLlama/expected.git
        GIT_TAG v${NEUTRINO_EXPECTED_VERSION}
        GIT_SHALLOW TRUE
        # No CMakeLists.txt there, so FetchContent_MakeAvailable only downloads.
        SOURCE_SUBDIR no-cmake-project
    )

    FetchContent_MakeAvailable(expected)

    add_library(expected INTERFACE)
    add_library(tl::expected ALIAS expected)
    target_include_directories(expected SYSTEM INTERFACE
        $<BUILD_INTERFACE:${expected_SOURCE_DIR}/include>
        $<INSTALL_INTERFACE:${CMAKE_INSTALL_INCLUDEDIR}>
    )
endfunction()
