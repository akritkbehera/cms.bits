package: libhipcxx
version: "10.2"
build_requires:
  - CMake
  - gmake
  - rocm-sources
requires:
  - gcc
  - rocm-hip
  - rocm-core
  - rocr-runtime
  - rocm-llvm
  - rocm-comgr
---
export ROCM_PROJECT=hipccl/hipccl3/libhipcxx
export ROCM_CMAKE_EXTRA_ARGS='-Dlibhipcxx_ENABLE_INSTALL_RULES=ON -Dlibhipcxx_ENABLE_CMAKE_TESTS=OFF -Dlibhipcxx_ENABLE_CODEGEN=OFF -DLIBCUDACXX_ENABLE_LIBCUDACXX_TESTS=OFF -DLIBCUDACXX_ENABLE_HIP=OFF -DLIBCUDACXX_ENABLE_CUDA=OFF -DBUILD_TESTING=OFF -DCMAKE_INSTALL_LIBDIR=lib'
#!include <rocm-libraries-build.sh>
