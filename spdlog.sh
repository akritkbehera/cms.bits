package: spdlog
version: 1.17.0
sources:
  - https://github.com/gabime/spdlog/archive/refs/tags/v%(version)s.tar.gz
build_requires:
  - CMake
  - gmake
requires:
  - gcc
  - fmt
---
tar -xzf "$SOURCEDIR/$SOURCE0" --strip-components=1 -C "$BUILDDIR"
cmake -S "$BUILDDIR" -B "$BUILDDIR/build" \
  -DCMAKE_INSTALL_PREFIX="$INSTALLROOT" \
  -DCMAKE_INSTALL_LIBDIR=lib \
  -DCMAKE_PREFIX_PATH="$FMT_ROOT" \
  -DSPDLOG_BUILD_SHARED=ON \
  -DSPDLOG_BUILD_TESTS=OFF \
  -DSPDLOG_BUILD_EXAMPLE=OFF \
  -DSPDLOG_BUILD_BENCH=OFF \
  -DSPDLOG_FMT_EXTERNAL=ON
cmake --build "$BUILDDIR/build" --parallel "${JOBS:-1}"
cmake --install "$BUILDDIR/build"
