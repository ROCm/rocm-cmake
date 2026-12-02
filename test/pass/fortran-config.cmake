# ######################################################################################################################
# Copyright (C) 2026 Advanced Micro Devices, Inc.
# ######################################################################################################################

set(HOOK [[include("${CMAKE_CURRENT_LIST_DIR}/../BASE-fortran/BASE-fortran-config.cmake" OPTIONAL)]])

# Writes a C package BASE whose rocm_export_targets takes FORTRAN_CONFIG when
# -DFORTRAN_CONFIG=ON.
function(write_c_package BASE)
    set(DIR ${TMP_DIR}/${BASE})
    file(WRITE ${DIR}/${BASE}.h "")
    file(
        WRITE ${DIR}/CMakeLists.txt
        "cmake_minimum_required(VERSION 3.5...3.31.0)
project(${BASE} NONE)
find_package(ROCmCMakeBuildTools)
include(ROCMInstallTargets)
include(ROCMSetupVersion)
rocm_setup_version(VERSION 1.0.0)
add_library(${BASE} INTERFACE)
rocm_install_targets(TARGETS ${BASE} INCLUDE \${CMAKE_CURRENT_SOURCE_DIR})
if(FORTRAN_CONFIG)
    rocm_export_targets(TARGETS ${BASE} FORTRAN_CONFIG)
else()
    rocm_export_targets(TARGETS ${BASE})
endif()
")
    set(C_PACKAGE_DIR ${DIR} PARENT_SCOPE)
endfunction()

# Writes a Fortran config package for BASE, like a binding installed after the C
# library: it finds the C package itself when it is the one requested.
function(write_fortran_package BASE CMAKE_DIR)
    file(
        WRITE ${CMAKE_DIR}/${BASE}-fortran/${BASE}-fortran-config.cmake
        "if(NOT TARGET ${BASE})
    include(CMakeFindDependencyMacro)
    find_dependency(${BASE})
endif()
if(NOT TARGET ${BASE}_fortran)
    add_library(${BASE}_fortran INTERFACE IMPORTED)
    set_target_properties(${BASE}_fortran PROPERTIES INTERFACE_LINK_LIBRARIES ${BASE})
endif()
set(${BASE}_Fortran_DIR \"\${CMAKE_CURRENT_LIST_DIR}\")
set(${BASE}_Fortran_FOUND TRUE)
")
endfunction()

# Installs the C package BASE, replacing a previous install, and tells whether its
# config has the hook.
function(install_c_package BASE)
    file(GLOB_RECURSE OLD ${PREFIX}/*/cmake/${BASE}/${BASE}-config.cmake)
    foreach(OLD_CONFIG ${OLD})
        get_filename_component(OLD_DIR ${OLD_CONFIG} DIRECTORY)
        file(REMOVE_RECURSE ${OLD_DIR})
    endforeach()
    install_dir(${C_PACKAGE_DIR} CMAKE_ARGS ${ARGN})
    file(GLOB_RECURSE CONFIG ${PREFIX}/*/cmake/${BASE}/${BASE}-config.cmake)
    get_filename_component(CONFIG_DIR ${CONFIG} DIRECTORY)
    get_filename_component(CMAKE_DIR ${CONFIG_DIR} DIRECTORY)
    file(READ ${CONFIG} CONTENT)
    string(REPLACE BASE ${BASE} LINE "${HOOK}")
    string(FIND "${CONTENT}" "${LINE}" HOOK_POS)
    set(CMAKE_DIR ${CMAKE_DIR} PARENT_SCOPE)
    set(HOOK_POS ${HOOK_POS} PARENT_SCOPE)
endfunction()

# Without FORTRAN_CONFIG, the config has no hook, and find_package(<package>) does not
# load an installed Fortran package. find_package(<package>-fortran) still does.
write_c_package(plain)
install_c_package(plain -DFORTRAN_CONFIG=OFF)
if(NOT HOOK_POS EQUAL -1)
    message(FATAL_ERROR "plain-config.cmake includes plain-fortran-config.cmake without FORTRAN_CONFIG.")
endif()
write_fortran_package(plain ${CMAKE_DIR})
configure_dir(${TEST_DIR}/fortranconfigcheck CMAKE_ARGS -DPKG=plain -DBASE=plain -DEXPECT_FORTRAN=OFF)
configure_dir(
    ${TEST_DIR}/fortranconfigcheck
    CMAKE_ARGS -DPKG=plain-fortran -DBASE=plain -DEXPECT_FORTRAN=ON -DEXPECT_FORTRAN_FOUND=TRUE
               -DEXPECT_FORTRAN_DIR=${CMAKE_DIR}/plain-fortran)

# With FORTRAN_CONFIG, the config has the hook.
write_c_package(withf)
install_c_package(withf -DFORTRAN_CONFIG=ON)
if(HOOK_POS EQUAL -1)
    message(FATAL_ERROR "withf-config.cmake does not include withf-fortran-config.cmake.")
endif()
file(RELATIVE_PATH CMAKE_DIR_REL ${PREFIX} ${CMAKE_DIR})

# No Fortran package installed: the include is a no-op.
configure_dir(${TEST_DIR}/fortranconfigcheck CMAKE_ARGS -DPKG=withf -DBASE=withf -DEXPECT_FORTRAN=OFF)

write_fortran_package(withf ${CMAKE_DIR})
foreach(PKG withf withf-fortran)
    configure_dir(
        ${TEST_DIR}/fortranconfigcheck
        CMAKE_ARGS -DPKG=${PKG} -DBASE=withf -DEXPECT_FORTRAN=ON -DEXPECT_FORTRAN_FOUND=TRUE
                   -DEXPECT_FORTRAN_DIR=${CMAKE_DIR}/withf-fortran)
endforeach()

# The include follows the install tree when it moves.
set(MOVED ${TMP_DIR}/moved)
file(COPY ${PREFIX}/ DESTINATION ${MOVED})
configure_dir(
    ${TEST_DIR}/fortranconfigcheck
    CMAKE_ARGS -DPKG=withf -DBASE=withf -Dwithf_DIR=${MOVED}/${CMAKE_DIR_REL}/withf -DEXPECT_FORTRAN=ON
               -DEXPECT_FORTRAN_FOUND=TRUE -DEXPECT_FORTRAN_DIR=${MOVED}/${CMAKE_DIR_REL}/withf-fortran)
