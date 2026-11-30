package: hipsparse
version: "10.1"
build_requires:
  - CMake
  - gmake
  - rocm-cmake
  - rocm-sources
requires:
  - gcc
  - rocm-hip
  - rocm-core
  - rocm-llvm
  - rocr-runtime
  - rocm-comgr
  - rocprim
  - rocsparse
---
#!include <rocm-libraries-build.sh>
