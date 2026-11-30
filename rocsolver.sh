package: rocsolver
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
  - rocblas
  - rocsparse
  - fmt
  - rocprim
---
#!include <rocm-libraries-build.sh>
