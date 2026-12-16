package: rocblas
version: "10.2"
build_requires:
  - origami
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
  - roctracer
  - hipblaslt
  - hipblas-common
  - Python
  - setuptools
  - pip
  - msgpack-cxx
  - boost
  - rocminfo
---
# pip maps any PIP_<OPTION> environment variable onto its own --<option>, and --root is a
# real pip flag (DESTDIR-style staging). So bits' package-root variable for the `pip`
# package, PIP_ROOT, is read by pip as --root and everything gets installed under
# $PIP_ROOT/<absolute target path> instead of the target. Keep the path, drop the name.
# (cmsdist never sees this: its package is py3-pip, so the variable is PY3_PIP_ROOT.)
PIP_PKG_ROOT="$PIP_ROOT"
unset PIP_ROOT

export PYTHONPATH=$SETUPTOOLS_ROOT/${PYTHON3_LIB_SITE_PACKAGES}:$PIP_PKG_ROOT/${PYTHON3_LIB_SITE_PACKAGES}${PYTHONPATH:+:$PYTHONPATH}

export ROCM_CMAKE_EXTRA_ARGS='-DCMAKE_PREFIX_PATH="$ROCM_HIP_ROOT;$ROCM_CORE_ROOT;$ROCM_LLVM_ROOT;$ROCR_RUNTIME_ROOT;$ROCM_COMGR_ROOT;$ROCM_CMAKE_ROOT;$SETUPTOOLS_ROOT;$PIP_PKG_ROOT" -DCMAKE_CXX_FLAGS="$ROCM_DEVICE_LIB_FLAG -I$BOOST_ROOT/include" -DROCTX_PATH=$ROCTRACER_ROOT/lib64 -Dorigami_DIR="$ORIGAMI_ROOT/lib/cmake/origami" -DPython3_ROOT_DIR="$PYTHON_ROOT" -DPython3_EXECUTABLE="$PYTHON_ROOT/bin/python3"'

# rocblas pip-installs Tensile into a nested virtualenv. Tensile is a legacy setup.py
# project with no pyproject.toml, so pip builds it in an isolated environment that has to
# fetch setuptools from an index -- which fails here. The flag makes it use the setuptools
# already on PYTHONPATH instead. It has to be the flag: pip ignores PIP_NO_BUILD_ISOLATION.
export ROCM_PRE_BUILD_HOOK='sed -i "s|-m pip install \${ARGN}|-m pip install --no-build-isolation \${ARGN}|" "$BUILDDIR/rocm-libraries/projects/rocblas/cmake/virtualenv.cmake"; grep -q -- "--no-build-isolation" "$BUILDDIR/rocm-libraries/projects/rocblas/cmake/virtualenv.cmake"'

export ROCM_EXTRA_SOURCES='shared/tensile'
#!include <rocm-libraries-build.sh>
