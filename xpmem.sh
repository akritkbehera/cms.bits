package: xpmem
version: "v2.6.3-20260218"
tag: 8ef21a81de33397352c9d8973b0d3102c84c139a
sources: 
 - https://github.com/hjelmn/xpmem/archive/%(tag_basename)s.tar.gz
build_requires:
 - autotools
requires:
 - gcc
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR" 

sh autogen.sh 
ls -l
./configure \
  --prefix=$INSTALLROOT \
  --enable-shared \
  --disable-static \
  --disable-dependency-tracking \
  --disable-kernel-module \
  --with-pic \
  --with-gnu-ld

make ${JOBS:+-j$JOBS}
make install

rm -rf $INSTALLROOT/etc
rm -f $INSTALLROOT/lib/lib*.la
rm -rf $INSTALLROOT/lib/pkgconfig
