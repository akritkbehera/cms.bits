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
