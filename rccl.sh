package: rccl
version: "10.1"
build_requires:
  - CMake
  - gmake
  - rocm-sources
requires:
  - fmt
  - gcc
  - rocm-core
  - rocm-llvm
  - rocr-runtime
  - amdsmi
  - rocm-hip
  - rocminfo
  - rocprofiler-register
  - rocm-smi-lib
  - roctracer
  - hipify
  - rocm-comgr
  - Python
---
# RCCL must detect the HIP runtime version from rocm-hip, not rocm-llvm.
export HIP_PATH="$ROCM_HIP_ROOT"
export ROCM_PRE_BUILD_HOOK='export ROCM_PATH=${ROCM_LLVM_ROOT}; export CC=${ROCM_LLVM_ROOT}/bin/amdclang; export CXX=${ROCM_LLVM_ROOT}/bin/amdclang++'
export ROCM_CMAKE_EXTRA_ARGS='-Dhipconfig_executable="$ROCM_HIP_ROOT/bin/hipconfig" -DBUILD_TESTS=OFF -DROCM_PATH=${ROCM_HIP_ROOT} -DROCM_CORE_PATH=${ROCM_CORE_ROOT} -DEXPLICIT_ROCM_VERSION="10.1.0" -DGPU_TARGETS="gfx90a;gfx942;gfx1100;gfx1102" -DCMAKE_CXX_FLAGS="--hip-device-lib-path=${ROCM_LLVM_ROOT}/amdgcn/bitcode -I${ROCM_CORE_ROOT}/include -include __clang_hip_runtime_wrapper.h -I${ROCTRACER_ROOT}/include" -DCMAKE_EXE_LINKER_FLAGS="-L${ROCM_HIP_ROOT}/lib -L${ROCTRACER_ROOT}/lib64 -L${ROCM_CORE_ROOT}/lib64" -DCMAKE_SHARED_LINKER_FLAGS="-L${ROCM_HIP_ROOT}/lib -L${ROCTRACER_ROOT}/lib64 -L${ROCM_CORE_ROOT}/lib64"'
export ROCM_POST_INSTALL_HOOK='mkdir -p "$INSTALLROOT/rccl/lib/cmake"; ln -sfn ../../lib/librccl.so "$INSTALLROOT/rccl/lib/librccl.so"; for config in "$INSTALLROOT"/lib/cmake/rccl/*.cmake; do ln -sfn "../../../lib/cmake/rccl/${config##*/}" "$INSTALLROOT/rccl/lib/cmake/${config##*/}"; done'
#!include <rocm-systems-build.sh>
