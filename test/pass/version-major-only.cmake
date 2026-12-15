# ######################################################################################################################
# Copyright (C) 2026 Advanced Micro Devices, Inc.
# ######################################################################################################################

file(MAKE_DIRECTORY ${TMP_DIR}/repo)
write_version_cmake(
    ${TMP_DIR}/repo
    "3 NO_GIT_TAG_VERSION"
    "
    test_expect_eq(\${PROJECT_VERSION_MAJOR} 3)
    test_expect_eq(\${PROJECT_VERSION_MINOR} 0)
    test_expect_eq(\${PROJECT_VERSION_PATCH} 0)
")
install_dir(${TMP_DIR}/repo)
