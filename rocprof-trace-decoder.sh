package: rocprof-trace-decoder
version: "10.1"
build_requires:
  - CMake
  - gmake
  - rocm-sources
requires:
  - gcc
  - rocm-comgr
  - Python
---
#!include <rocm-systems-build.sh>
