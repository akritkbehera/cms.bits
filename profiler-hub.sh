package: profiler-hub
version: "10.1"
build_requires:
  - CMake
  - gmake
  - rocm-sources
requires:
  - gcc
  - fmt
---
export ROCM_SYSTEMS_DIR=profilers
export ROCM_CMAKE_EXTRA_ARGS='-DCMAKE_PREFIX_PATH="$FMT_ROOT"'
#!include <rocm-systems-build.sh>
