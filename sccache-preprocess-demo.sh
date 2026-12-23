package: sccache-preprocess-demo
version: "1.0"
build_requires:
 - sccache
requires:
 - gcc
---
set -eu
: "${BITS_SCCACHE_BINARY:?Bits must enable sccache}"
: "${BITS_SCCACHE_WRAPPER_DIR:?Bits must provide compiler wrappers}"

cat > "$BUILDDIR/config.h" <<'HEADER'
#define VALUE 7 /* alpha */
HEADER
cat > "$BUILDDIR/probe.c" <<SOURCE
#include "config.h"
int value(void) { return VALUE; }
const char *build_tag(void) { return "$PKGHASH"; }
SOURCE

# A changed comment leaves preprocessing and the object unchanged.
"$GCC_ROOT/bin/gcc" -E -P "$BUILDDIR/probe.c" > "$BUILDDIR/preprocessed-1"
gcc -O2 -c "$BUILDDIR/probe.c" -o "$BUILDDIR/first.o"
sed -i 's/alpha/bravo/' "$BUILDDIR/config.h"
"$GCC_ROOT/bin/gcc" -E -P "$BUILDDIR/probe.c" > "$BUILDDIR/preprocessed-2"
cmp "$BUILDDIR/preprocessed-1" "$BUILDDIR/preprocessed-2"
gcc -O2 -c "$BUILDDIR/probe.c" -o "$BUILDDIR/second.o"
cmp "$BUILDDIR/first.o" "$BUILDDIR/second.o"

# A changed macro changes preprocessing and the compiled object.
sed -i 's/VALUE 7/VALUE 9/' "$BUILDDIR/config.h"
"$GCC_ROOT/bin/gcc" -E -P "$BUILDDIR/probe.c" > "$BUILDDIR/preprocessed-3"
! cmp -s "$BUILDDIR/preprocessed-2" "$BUILDDIR/preprocessed-3"
gcc -O2 -c "$BUILDDIR/probe.c" -o "$BUILDDIR/third.o"
! cmp -s "$BUILDDIR/second.o" "$BUILDDIR/third.o"

install -D -m 0644 "$BUILDDIR/probe.c" \
  "$INSTALLROOT/share/sccache-preprocess-demo/probe.c"
