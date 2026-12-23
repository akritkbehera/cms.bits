package: sccache-hip-demo
version: "1.0"
build_requires:
 - sccache
requires:
 - rocm-hip
 - rocm-llvm
---
set -eu
: "${BITS_SCCACHE_BINARY:?Bits must enable sccache for this package}"
: "${BITS_SCCACHE_WRAPPER_DIR:?Bits must provide compiler wrappers}"
: "${SCCACHE_SERVER_UDS:?Bits must provide a package sccache server}"

cat > "$BUILDDIR/demo.hip" <<'HIP_SOURCE'
#include <hip/hip_runtime.h>
__global__ void add_one(const float *input, float *output) {
  int i = blockIdx.x * blockDim.x + threadIdx.x;
  output[i] = input[i] + 1.0f;
}
HIP_SOURCE

hipcc -O2 --offload-arch=gfx90a -c "$BUILDDIR/demo.hip" -o "$BUILDDIR/first.o"
hipcc -O2 --offload-arch=gfx90a -c "$BUILDDIR/demo.hip" -o "$BUILDDIR/second.o"
"$BITS_SCCACHE_WRAPPER_DIR/bits-sccache" "$ROCM_HIP_ROOT/bin/hipcc" \
  -O2 --offload-arch=gfx90a -c "$BUILDDIR/demo.hip" -o "$BUILDDIR/third.o"

test -s "$BUILDDIR/first.o"
test -s "$BUILDDIR/second.o"
test -s "$BUILDDIR/third.o"
install -D -m 0644 "$BUILDDIR/demo.hip" "$INSTALLROOT/share/sccache-hip-demo/demo.hip"
