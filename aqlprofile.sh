package: aqlprofile
version: "10.2"
build_requires:
  - CMake
  - gmake
  - rocm-sources
requires:
  - gcc
  - rocm-core
  - rocr-runtime
---
#!include <rocm-systems-build.sh>
