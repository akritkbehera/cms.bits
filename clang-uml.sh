package: clang-uml
version: 0.6.3
variables:
  tag: a9ec80c0c2b474bfd8c5ec10f5f84bc78931d858
  branch: v0.6.3
  github_user: bkryza
sources:
  - git+https://github.com/%(github_user)s/clang-uml.git?obj=%(branch)s/%(tag)s&export=%(package)s-%(version)s&output=/%(package)s-%(version)s-%(tag)s.tgz
patches:
  - clang-uml-clang23.patch
  - clang-uml-yamlcpp.patch
build_requires:
  - CMake
  - ninja
requires:
  - gcc
  - yaml-cpp
  - llvm
  - zlib
  - zstd
  - libxml2
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"
patch -p1 < "$SOURCEDIR/$PATCH0"
patch -p1 < "$SOURCEDIR/$PATCH1"
# GCC already searches its standard headers; re-adding /usr/include as
# -isystem breaks libstdc++'s #include_next <stdlib.h> after relocation.
sed -i 's/if(APPLE OR (LLVM_VERSION_MAJOR GREATER_EQUAL 16))/if(APPLE OR (LLVM_VERSION_MAJOR GREATER_EQUAL 16 AND NOT CMAKE_CXX_COMPILER_ID STREQUAL "GNU"))/' \
    "$BUILDDIR/cmake/LLVMSetup.cmake"

cmake_args=(
    -G Ninja
    -S "$BUILDDIR"
    -B "$BUILDDIR/build"
    -DCMAKE_INSTALL_PREFIX="$INSTALLROOT"
    -DCMAKE_BUILD_TYPE=%(cms_build_type)s
    -DGIT_VERSION="%(version)s"
    -DCMAKE_PREFIX_PATH="${YAML_CPP_ROOT};${ZLIB_ROOT}"
    -DBUILD_TESTING=OFF
)
if [ "$(uname -m)" = "aarch64" ]; then
    cmake_args+=(-DCMAKE_CXX_FLAGS="-Wno-sign-compare")
fi
cmake "${cmake_args[@]}"
ninja -C "$BUILDDIR/build" -v ${JOBS:+-j$JOBS}
ninja -C "$BUILDDIR/build" -v ${JOBS:+-j$JOBS} install
