package: hipblaslt
version: "10.2"
patches:
  - hipsparselt-use-installed-stinkytofu.patch
  - hipblaslt-create-return-status.patch
build_requires:
  - CMake
  - gmake
  - rocm-cmake
  - rocm-sources
requires:
  - gcc
  - zlib
  - rocm-hip
  - rocm-core
  - rocm-llvm
  - rocr-runtime
  - rocm-comgr
  - hipblas-common
  - origami
  - stinkytofu
  - roctracer
  - rocm-smi-lib
  - msgpack-cxx
  - boost
  - google-test
  - amdsmi
  - Python
---
export ROCM_PRE_BUILD_HOOK='for patch in hipsparselt-use-installed-stinkytofu.patch hipblaslt-create-return-status.patch; do
  patch -p3 -d "$BUILDDIR/rocm-libraries/projects/hipblaslt" < "$SOURCEDIR/$patch" || exit 1
done'
export ROCM_EXTRA_SOURCES='shared/stinkytofu/src/conversion/rocisa'
# The spec says $PYTHON3_ROOT, but this tree's package is `Python`, so the variable is
# $PYTHON_ROOT -- $PYTHON3_ROOT expands to nothing and the setting is silently lost.
# CMake then falls back to the activated venv (3.9, no headers) and Development.Module
# comes up missing, so pin the tree's Python explicitly.
export ROCM_CMAKE_EXTRA_ARGS='-DHIPBLASLT_ENABLE_THEROCK=ON -DCMAKE_CXX_FLAGS="$ROCM_DEVICE_LIB_FLAG -I$ROCTRACER_ROOT/include" -DHIPBLASLT_ENABLE_DEVICE=off -DHIPBLASLT_ENABLE_CLIENT=off -DHIPBLASLT_ENABLE_ROCROLLER=OFF -DPython3_FIND_VIRTUALENV=STANDARD -DPython3_ROOT_DIR="$PYTHON_ROOT" -DPython3_EXECUTABLE="$PYTHON_ROOT/bin/python3" -DPython3_INCLUDE_DIR="$PYTHON_ROOT/include/python${PYTHON_MAJOR_MINOR_VERSION}"'
#!include <rocm-libraries-build.sh>
