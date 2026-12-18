package: gosamcontrib
version: "2.0-20180708"
sources:
 - https://s3.cern.ch/bitsrep/SOURCES/cache/6b/6b79e39094be02e31717e1f7a6574339/gosam-contrib-2.0-20180708.tar.gz
patches:
 - gosamcontrib-module-patch.patch
requires:
 - qgraf
 - form
 - gcc
build_requires:
 - gmake
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

patch -p1 <$SOURCEDIR/$PATCH0

CXX="$(which c++) -fPIC"
CC="$(which gcc) -fPIC"
FC="$(which gfortran) -std=legacy"
PLATF_CONF_OPTS="--enable-shared --enable-static"

./configure $PLATF_CONF_OPTS \
            --prefix="$INSTALLROOT" \
            --bindir="$INSTALLROOT/bin" \
            $( [[ $(uname -m) == riscv64 ]] && echo "--build=$(uname -m)-unknown-linux-gnu" ) \
            --libdir="$INSTALLROOT/lib" \
            CXX="$CXX" CC="$CC" FC="$FC" F77="$FC"

make ${JOBS:+-j$JOBS} all
make install
rm $INSTALLROOT/lib/*.la
