package: rocm-sha256
version: "10.2"
sources:
  - file://rocm/sha256-config.cmake
build_requires:
  - CMake
  - gmake
  - rocm-sources
requires:
  - gcc
  - rocm-core
  - rocr-runtime
  - rocm-llvm
  - rocm-comgr
---
export ROCM_PROJECT=sha256
export ROCM_SYSTEMS_DIR=shared
export ROCM_PRE_BUILD_HOOK='echo "install(TARGETS rocm-sha256 ARCHIVE DESTINATION lib)" >> "$BUILDDIR/rocm-systems/shared/sha256/CMakeLists.txt"'
export ROCM_POST_INSTALL_HOOK='
mkdir -p "$INSTALLROOT/lib/cmake/rocm-sha256" "$INSTALLROOT/include"
cp "$BUILDDIR/build/librocm-sha256.a" "$INSTALLROOT/lib/"
cp -r "$BUILDDIR/rocm-systems/shared/sha256/include/rocm" "$INSTALLROOT/include/"
cp "$SOURCEDIR/$SOURCE0" "$INSTALLROOT/lib/cmake/rocm-sha256/rocm-sha256-config.cmake"
'
#!include <rocm-systems-build.sh>
