package: rocm-comgr
version: "10.2"
sources:
  - https://github.com/ROCm/llvm-project/archive/refs/tags/therock-%(version)s.tar.gz
build_requires:
  - CMake
  - ninja
requires:
  - rocm-llvm
  - rocm-core
  - zlib
  - zstd
  - libxml2
  - gcc
---
tar -xzf "$SOURCEDIR/${SOURCE0}" --strip-components=1 -C "$BUILDDIR"

cmake -G "Unix Makefiles" \
  -S "$BUILDDIR/amd/comgr" \
  -B "$BUILDDIR/build-comgr" \
  -DCMAKE_INSTALL_PREFIX="$INSTALLROOT" \
  -DCMAKE_C_COMPILER=$ROCM_LLVM_ROOT/lib/llvm/bin/clang \
  -DCMAKE_CXX_COMPILER=$ROCM_LLVM_ROOT/lib/llvm/bin/clang++ \
  -DCMAKE_BUILD_TYPE=Release \
  -DCOMGR_BUILD_SHARED_LIBS=ON \
  -DCMAKE_INSTALL_LIBDIR=lib \
  -DCOMGR_STATIC_LLVM=ON \
  -DBUILD_TESTING=OFF \
  -DCMAKE_PREFIX_PATH="$ROCM_LLVM_ROOT;$ZLIB_ROOT;$ZSTD_ROOT;$LIBXML2_ROOT"

make -C "$BUILDDIR/build-comgr" ${JOBS:+-j$JOBS} VERBOSE=1
make -C "$BUILDDIR/build-comgr" install VERBOSE=1
