# ######################################################################################################################
# Copyright (C) 2026 Advanced Micro Devices, Inc.
# ######################################################################################################################

# A major-only SOVERSION must not collapse to 0.
install_dir(${TEST_DIR}/libsimple CMAKE_ARGS -DBUILD_SHARED_LIBS=On -DCMAKE_WINDOWS_EXPORT_ALL_SYMBOLS=On
            -DSIMPLE_SOVERSION=3)
if(NOT WIN32 AND NOT APPLE)
    test_expect_file(${PREFIX}/lib/libsimple.so.3)
    test_expect_file(${PREFIX}/lib/libsimple.so.3.0)

    test_exec(COMMAND ldd ${PREFIX}/bin/simple-main OUTPUT_VARIABLE LIBS)
    test_expect_matches("${LIBS}" "libsimple.so.3 =>")
endif()
