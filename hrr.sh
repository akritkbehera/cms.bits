package: hrr
version: "10.2"
build_requires:
  - CMake
  - gmake
  - rocm-sources
requires:
  - gcc
  - rocm-core
  - rocr-runtime
  - rocm-llvm
  - rocm-comgr
---
export ROCM_CMAKE_EXTRA_ARGS='-DHRR_BUILD_PLAYBACK=OFF -DHRR_BUILD_TESTS=OFF'
#!include <rocm-systems-build.sh>
