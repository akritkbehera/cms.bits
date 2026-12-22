package: openzl
version: 0.3.0
prepend_path:
  PATH: $OPENZL_ROOT/bin
  PYTHONPATH: $OPENZL_ROOT/${PYTHON3_LIB_SITE_PACKAGES}
sources:
  - https://github.com/meta/openzl/archive/refs/tags/v%(version)s.tar.gz
patches:
  - openzl-external-deps.patch
  - openzl-cli-python.patch
build_requires:
  - CMake
  - gmake
  - py-nanobind
requires:
  - zstd
  - lz4
  - Python
---
#!include <compilation-flags.file>

tar -xzf "$SOURCEDIR/${SOURCE0}" --strip-components=1 -C "$BUILDDIR"
for ((num=0; num<${PATCH_COUNT:-0}; num++)); do
  patch_name="PATCH${num}"
  patch -p1 -d "$BUILDDIR" < "$SOURCEDIR/${!patch_name}"
done
rm -rf tools/training/tests
export PYTHONPATH="${PYTHON3PATH:-${PYTHONPATH:-}}"

cmake -S . -B build \
  -DCMAKE_BUILD_TYPE="%(cms_build_type)s" \
  -DCMAKE_INSTALL_PREFIX="$INSTALLROOT" \
  -DCMAKE_INSTALL_LIBDIR=lib \
  -DCMAKE_PREFIX_PATH="${CMAKE_PREFIX_PATH:-};${ZSTD_ROOT};${LZ4_ROOT};${PY_NANOBIND_ROOT}" \
  -DBUILD_SHARED_LIBS=OFF \
  -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DPython_EXECUTABLE="${PYTHON_ROOT}/bin/python3" \
  -Dnanobind_DIR="$("${PYTHON_ROOT}/bin/python3" -m nanobind --cmake_dir)" \
  -DOPENZL_BUILD_SHARED_LIBS=ON \
  -DOPENZL_INSTALL=ON \
  -DOPENZL_CPP_INSTALL=ON \
  -DOPENZL_BUILD_CPP=ON \
  -DOPENZL_BUILD_ALL=OFF \
  -DOPENZL_BUILD_TESTS=OFF \
  -DOPENZL_BUILD_BENCHMARKS=OFF \
  -DOPENZL_BUILD_EXAMPLES=OFF \
  -DOPENZL_BUILD_CLI=ON \
  -DOPENZL_BUILD_TOOLS=OFF \
  -DOPENZL_BUILD_CUSTOM_PARSERS=ON \
  -DOPENZL_BUILD_PYTHON_EXT=ON \
  -DOPENZL_BUILD_PYTHON_EXT_TESTS=OFF \
  -DOPENZL_BUILD_PYTHON_DEMO=OFF \
  -DOPENZL_BUILD_PARQUET_TOOLS=OFF \
  -DOPENZL_BUILD_WASM=OFF \
  -DFETCHCONTENT_FULLY_DISCONNECTED=ON
make -C build ${JOBS:+-j$JOBS} VERBOSE=1 openzl openzl_cpp zli ext
cmake --install build
