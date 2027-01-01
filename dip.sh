package: dip
version: "v6.6.2"
sources:
  - https://cmsrep.s3.cern.ch/SOURCES/cache/16/160080fd9bd2dcf0ece5460ff75e9c88/dip-v6.6.2.tgz
build_requires:
  - CMake
  - gmake
requires:
  - log4cplus
  - gcc
---
tar -xzf "$SOURCEDIR/$SOURCE0" -C "$BUILDDIR"
cmake -S "$BUILDDIR/dip-v6.6.2" -B "$BUILDDIR/build" \
  -DCMAKE_INSTALL_PREFIX="$INSTALLROOT" \
  -DCMAKE_BUILD_TYPE=Release \
  -DDIP_VERSION="6.6.2" \
  -DWITH_JNI=OFF \
  -DDIP_ACC=OFF \
  -DCMAKE_PREFIX_PATH="$LOG4CPLUS_ROOT"
cmake --build "$BUILDDIR/build" ${JOBS:+--parallel $JOBS} -- VERBOSE=1
cmake --install "$BUILDDIR/build"

rm -rf "$INSTALLROOT/lib/cmake"
