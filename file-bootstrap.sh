package: file-bootstrap
version: "5.45"
variables:
  tag: FILE5_45
sources:
  - https://github.com/file/file/archive/%(tag)s.tar.gz
requires:
 - autotools
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

autoreconf -fiv
./configure --prefix="$INSTALLROOT" \
  --disable-shared --enable-static --disable-xzlib --disable-zstdlib
make ${JOBS:+-j$JOBS}
make install
