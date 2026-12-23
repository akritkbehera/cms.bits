package: sccache-cuda-demo
version: "1.0"
build_requires:
 - sccache
requires:
 - cuda
 - gcc
---
set -eu
: "${BITS_SCCACHE_BINARY:?Bits must enable sccache for this package}"
: "${BITS_SCCACHE_WRAPPER_DIR:?Bits must provide compiler wrappers}"
: "${SCCACHE_SERVER_UDS:?Bits must provide a package sccache server}"
: "${SCCACHE_BASEDIRS:?Bits must normalize build paths}"

cat > "$BUILDDIR/demo.cu" <<'CUDA_SOURCE'
extern "C" __global__ void add_one(const float *input, float *output) {
  int i = blockIdx.x * blockDim.x + threadIdx.x;
  output[i] = input[i] + 1.0f;
}
CUDA_SOURCE

# The first invocation fills the cache. The next two must hit the same nvcc,
# PTX, and CUBIN entries, including the explicit launcher form used by CMake.
nvcc -std=c++17 -arch=sm_80 -c "$BUILDDIR/demo.cu" -o "$BUILDDIR/first.o"
nvcc -std=c++17 -arch=sm_80 -c "$BUILDDIR/demo.cu" -o "$BUILDDIR/second.o"
"$BITS_SCCACHE_WRAPPER_DIR/bits-sccache" "$CUDA_ROOT/bin/nvcc" \
  -std=c++17 -arch=sm_80 -c "$BUILDDIR/demo.cu" -o "$BUILDDIR/third.o"

test -s "$BUILDDIR/first.o"
test -s "$BUILDDIR/second.o"
test -s "$BUILDDIR/third.o"
install -D -m 0644 "$BUILDDIR/demo.cu" "$INSTALLROOT/share/sccache-cuda-demo/demo.cu"

# CMake may resolve a symlinked work directory before forming compiler commands.
physical_build_dir=$(realpath "$BUILDDIR")
nvcc -std=c++17 -arch=sm_80 -c "$physical_build_dir/demo.cu" -o "$physical_build_dir/physical.o"
