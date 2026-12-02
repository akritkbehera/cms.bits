package: mpich
version: v4.3.2
variables:
  tag: 15f59ab2b740539472dfd130f7fe01b61c28bba4
sources: 
 - git+https://github.com/pmodels/mpich.git?obj=4.3.x/%(tag)s&export=mpich-%(version)s&submodules=1&output=/mpich-%(version)s.tar.gz
build_requires:
 - autotools
requires:
 - Python
 - gcc
 - libfabric
 - ucx
 - hwloc
 - xpmem
 - cuda
 - "rocm-hip:.*_(amd64|x86_64)_"
---
#!include <rocm-flags.file>

export PYTHONHOME=$PYTHON_ROOT
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"
rm -rf modules/hwloc
sed -e's/do_hwloc=.*/do_hwloc=no/' -i autogen.sh
rm -rf modules/libfabric
sed -e's/do_ofi=.*/do_ofi=no/' -i autogen.sh
rm -rf modules/ucx
sed -e's/do_ucx=.*/do_ucx=no/' -i autogen.sh

./autogen.sh
configure_args=(
  --prefix="$INSTALLROOT"
  --enable-error-checking="all"
  --enable-tag-error-bits=yes
  --enable-fast=O2,ndebug,sse2
  --enable-cxx
  --enable-romio
  --disable-mpi-abi
  --enable-versioning
  --enable-threads=multiple
  --enable-thread-cs=default
  --disable-dependency-tracking
  --disable-silent-rules
  --disable-maintainer-mode
  --enable-shared
  --disable-static
  --enable-nemesis-shm-collectives
  --without-hip
  --without-ze
  --with-pic
  --with-gnu-ld
  --with-libfabric="$LIBFABRIC_ROOT"
  --with-ucx="$UCX_ROOT"
  --with-hwloc="$HWLOC_ROOT"
  --without-netloc
  --with-xpmem="$XPMEM_ROOT"
  --with-yaksa=embedded
  --with-device=ch4:ucx
  )

# The frozen CMSSW_20_1_X reference has no CUDA fatbin or CUDA runtime linkage
# in libmpi. Keep CUDA in the declared dependency environment, as CMSDIST does,
# but build this MPICH variant without CUDA device support to match that payload.
configure_args+=("--without-cuda")

./configure "${configure_args[@]}"

make ${JOBS:+-j$JOBS} V=1
make install
