# The first directory to include the modules: include_guard(GLOBAL) makes it the
# only one that processes them.
list(APPEND CMAKE_MODULE_PATH "${NEUTRINO_CMAKE_DIR}")
include(NeutrinoInit)
