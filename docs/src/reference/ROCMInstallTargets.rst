.. meta::
  :description: ROCm CMake
  :keywords: ROCm, Cmake, library, api, AMD

.. _rocminstalltargets:

****************************************************
ROCMInstallTargets
****************************************************

Commands
--------

.. cmake:command:: rocm_install

.. code-block:: cmake

    rocm_install(TARGETS <target>... [<arg>...])
    rocm_install(<FILES | PROGRAMS> <file>... [<arg>...])
    rocm_install(DIRECTORY <dir>... [<arg>...])
    rocm_install(SCRIPT <file> [<arg>...])
    rocm_install(CODE <code> [<arg>...])
    rocm_install(EXPORT <export-name> [<arg>...])

Wraps installers to install to the correct component (devel or runtime) unless COMPONENT is specified. The TARGETS signature wraps ``rocm_install_targets``, all other signatures wrap ``install``.

.. cmake:command:: rocm_install_targets

.. code-block:: cmake

    rocm_install_targets(
        TARGETS <target>...
        [PREFIX <path>]
        [EXPORT <export-file>]
        [INCLUDE <directory>...]
        [COMPONENT <component>]
    )

Install targets into the appropriate directory. Unless COMPONENT is specified, libraries will be installed to the base package and namelinked in the ``devel`` package, and everything else will be installed to the ``devel`` package.

.. cmake:command:: rocm_export_targets

.. code-block:: cmake

    rocm_export_targets(
        [NAMESPACE <namespace>]
        [EXPORT <export>]
        [INCLUDE <cmake-file>...]
        [NAME <name>]
        [COMPATIBILITY <compatibility>]
        [PREFIX <prefix>]
        [TARGETS <targets>...]
        [DEPENDS [PACKAGE <package-name>]...]
        [STATIC_DEPENDS [PACKAGE <package-name>]...]
        [FORTRAN_CONFIG]
    )

Export the installed targets so they can be consumed with ``find_package``.

With ``FORTRAN_CONFIG``, the generated ``<package>-config.cmake`` also includes
``../<package>-fortran/<package>-fortran-config.cmake``, relative to its own directory, if it
exists, after the targets. ``find_package(<package>)`` then also loads the package's
Fortran bindings when they are installed.
