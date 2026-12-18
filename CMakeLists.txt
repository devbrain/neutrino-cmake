# =============================================================================
# neutrino-cmake - CMake Tooling for the Neutrino Ecosystem
# =============================================================================
# This CMakeLists.txt is for testing the neutrino-cmake modules themselves.
# It is NOT required for consumers - they just include NeutrinoInit.cmake.
# =============================================================================

cmake_minimum_required(VERSION 3.20)

project(neutrino-cmake
    VERSION 1.0.0
    DESCRIPTION "CMake tooling for the Neutrino C++ ecosystem"
    LANGUAGES CXX
)

# Add our cmake directory to the module path
list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/cmake")

# Include the init module (this tests that all modules load correctly)
include(NeutrinoInit)

# =============================================================================
# Self-Tests
# =============================================================================

option(NEUTRINO_CMAKE_BUILD_TESTS "Build neutrino-cmake tests" ${PROJECT_IS_TOP_LEVEL})

if(NEUTRINO_CMAKE_BUILD_TESTS)
    enable_testing()
    find_package(Python3 REQUIRED COMPONENTS Interpreter)

    # -------------------------------------------------------------------------
    # Test 1: Verify all modules are included
    # -------------------------------------------------------------------------
    add_test(
        NAME "modules_loaded"
        COMMAND ${CMAKE_COMMAND} -E echo "All modules loaded successfully"
    )

    # -------------------------------------------------------------------------
    # Test 2: Test project generation script
    # -------------------------------------------------------------------------
    set(_test_project_dir "${CMAKE_BINARY_DIR}/test-lib")

    add_test(
        NAME "generator_creates_project"
        COMMAND ${CMAKE_COMMAND} -E rm -rf "${_test_project_dir}"
    )

    add_test(
        NAME "generator_runs"
        COMMAND ${Python3_EXECUTABLE} "${CMAKE_CURRENT_SOURCE_DIR}/scripts/neutrino-new.py"
            test-lib
            --type=header-only
            --std=20
            --output "${CMAKE_BINARY_DIR}"
            --force
    )
    set_tests_properties(generator_runs PROPERTIES
        DEPENDS generator_creates_project
    )

    add_test(
        NAME "generator_output_exists"
        COMMAND ${CMAKE_COMMAND} -E cat "${_test_project_dir}/CMakeLists.txt"
    )
    set_tests_properties(generator_output_exists PROPERTIES
        DEPENDS generator_runs
    )

    # -------------------------------------------------------------------------
    # Test 3: Generated project configures
    # -------------------------------------------------------------------------
    add_test(
        NAME "generated_project_configures"
        COMMAND ${CMAKE_COMMAND}
            -S "${_test_project_dir}"
            -B "${_test_project_dir}/build"
            -DNEUTRINO_CMAKE_DIR=${CMAKE_CURRENT_SOURCE_DIR}/cmake
            -DNEUTRINO_TEST_LIB_BUILD_TESTS=OFF
            -DNEUTRINO_TEST_LIB_BUILD_EXAMPLES=OFF
    )
    set_tests_properties(generated_project_configures PROPERTIES
        DEPENDS generator_output_exists
    )

    # -------------------------------------------------------------------------
    # Test 4: Test dependency fetching (doctest as example)
    # -------------------------------------------------------------------------
    add_test(
        NAME "fetch_doctest"
        COMMAND ${CMAKE_COMMAND}
            -DNEUTRINO_CMAKE_DIR=${CMAKE_CURRENT_SOURCE_DIR}/cmake
            -S "${CMAKE_CURRENT_SOURCE_DIR}/cmake/tests/doctest"
            -B "${CMAKE_CURRENT_BINARY_DIR}/test-fetch-doctest"
    )

    # -------------------------------------------------------------------------
    # Test 5: What the modules publish is seen outside the directory that
    # processed them (include_guard(GLOBAL))
    # -------------------------------------------------------------------------
    # A fresh cache each run: values cached by an earlier run would hide the bug
    add_test(
        NAME "module_results_clean"
        COMMAND ${CMAKE_COMMAND} -E rm -rf "${CMAKE_CURRENT_BINARY_DIR}/test-scopes"
    )
    add_test(
        NAME "module_results_visible_everywhere"
        COMMAND ${CMAKE_COMMAND}
            -DNEUTRINO_CMAKE_DIR=${CMAKE_CURRENT_SOURCE_DIR}/cmake
            -DNEUTRINO_ENABLE_ASAN=ON
            -S "${CMAKE_CURRENT_SOURCE_DIR}/cmake/tests/scopes"
            -B "${CMAKE_CURRENT_BINARY_DIR}/test-scopes"
    )
    set_tests_properties(module_results_clean PROPERTIES FIXTURES_SETUP scopes_fresh)
    set_tests_properties(module_results_visible_everywhere PROPERTIES FIXTURES_REQUIRED scopes_fresh)

    # -------------------------------------------------------------------------
    # Test 6: A system SDL3 is used from 3.4.22 on; an older one is passed over
    # for the fetch (a stand-in source tree here, so nothing is downloaded)
    # -------------------------------------------------------------------------
    foreach(_case "3.4.0;fetched" "3.4.20;fetched" "3.4.22;system" "3.6.0;system")
        list(GET _case 0 _version)
        list(GET _case 1 _expect)
        add_test(
            NAME "sdl3_system_${_version}_${_expect}"
            COMMAND ${CMAKE_COMMAND}
                -DNEUTRINO_CMAKE_DIR=${CMAKE_CURRENT_SOURCE_DIR}/cmake
                -DSYSTEM_SDL3_VERSION=${_version}
                -DEXPECT=${_expect}
                -S "${CMAKE_CURRENT_SOURCE_DIR}/cmake/tests/sdl3_system"
                -B "${CMAKE_CURRENT_BINARY_DIR}/test-sdl3-system-${_version}"
        )
    endforeach()

    foreach(_case parent default ON OFF)
        add_test(NAME "bstream_${_case}"
            COMMAND ${CMAKE_COMMAND}
                -DNEUTRINO_CMAKE_DIR=${CMAKE_CURRENT_SOURCE_DIR}/cmake
                -DSCENARIO=${_case}
                -S "${CMAKE_CURRENT_SOURCE_DIR}/cmake/tests/bstream"
                -B "${CMAKE_CURRENT_BINARY_DIR}/test-bstream-${_case}"
        )
    endforeach()

    add_test(NAME local_ci_runner
        COMMAND ${Python3_EXECUTABLE} -m unittest discover
            -s "${CMAKE_CURRENT_SOURCE_DIR}/scripts/tests" -v
    )
endif()

# =============================================================================
# Installation
# =============================================================================

option(NEUTRINO_CMAKE_INSTALL "Install neutrino-cmake modules" ${PROJECT_IS_TOP_LEVEL})

if(NEUTRINO_CMAKE_INSTALL)
    include(GNUInstallDirs)

    # Install cmake modules
    install(
        DIRECTORY cmake/
        DESTINATION "${CMAKE_INSTALL_DATADIR}/cmake/neutrino-cmake"
        FILES_MATCHING
            PATTERN "*.cmake"
    )

    # Install scripts
    install(
        PROGRAMS scripts/neutrino-new.py
        DESTINATION "${CMAKE_INSTALL_BINDIR}"
        RENAME neutrino-new
    )

    # Install templates
    install(
        DIRECTORY templates/
        DESTINATION "${CMAKE_INSTALL_DATADIR}/neutrino-cmake/templates"
        FILES_MATCHING
            PATTERN "*.in"
            PATTERN "*.cmake"
    )
endif()

# =============================================================================
# Summary
# =============================================================================

message(STATUS "")
message(STATUS "neutrino-cmake ${PROJECT_VERSION} Configuration:")
message(STATUS "  Build tests:  ${NEUTRINO_CMAKE_BUILD_TESTS}")
message(STATUS "  Install:      ${NEUTRINO_CMAKE_INSTALL}")
message(STATUS "")
message(STATUS "Modules available at: ${NEUTRINO_CMAKE_DIR}")
message(STATUS "")
