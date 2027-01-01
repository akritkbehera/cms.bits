package: liburing
version: "2.15"
sources:
  - https://github.com/axboe/liburing/archive/refs/tags/liburing-%(version)s.tar.gz
build_requires:
  - gmake
requires:
  - gcc
---
tar -xzf "$SOURCEDIR/$SOURCE0" --strip-components=1 -C "$BUILDDIR"
mkdir -p "$INSTALLROOT"
./configure \
  --prefix="$INSTALLROOT" \
  --libdir="$INSTALLROOT/lib" \
  --libdevdir="$INSTALLROOT/lib" \
  --includedir="$INSTALLROOT/include" \
  --mandir="$INSTALLROOT/share/man"
# Keep installed headers usable on hosts with older kernel headers too.
# Use configure's own fallback instead of baking in the build host's blkdev.h.
sed -i '/^#include <linux\/blkdev.h>$/c\
#include <linux/ioctl.h>\
#ifndef BLOCK_URING_CMD_DISCARD\
#define BLOCK_URING_CMD_DISCARD _IO(0x12, 0)\
#endif' src/include/liburing/compat.h
make -C src ${JOBS:+-j$JOBS}
make -C src install prefix="$INSTALLROOT" libdir="$INSTALLROOT/lib" \
  libdevdir="$INSTALLROOT/lib" includedir="$INSTALLROOT/include"
rm -f "$INSTALLROOT"/lib/*.a

mkdir -p "$INSTALLROOT/etc/scram.d"
cat > "$INSTALLROOT/etc/scram.d/liburing.xml" <<'LIBURING_TOOL_EOF'
<tool revision="1">
  <lib name="uring"/>
  <client>
    <environment name="INCLUDE"      default="$TOOL_BASE/include"/>
    <environment name="LIBDIR"       default="$TOOL_BASE/lib"/>
  </client>
</tool>
LIBURING_TOOL_EOF
