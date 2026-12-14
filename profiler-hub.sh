package: profiler-hub
version: "10.2"
build_requires:
  - json
  - spdlog
  - sqlite
  - CMake
  - gmake
  - rocm-sources
requires:
  - gcc
  - fmt
---
export ROCM_SYSTEMS_DIR=profilers
export ROCM_CMAKE_EXTRA_ARGS='-DCMAKE_PREFIX_PATH="$FMT_ROOT;$SQLITE_ROOT;$SPDLOG_ROOT;$JSON_ROOT" -DPROFILER_HUB_BUILD_TESTS=OFF'
#!include <rocm-systems-build.sh>
