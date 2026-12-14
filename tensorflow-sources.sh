package: tensorflow-sources
version: "2.22.0"
variables:
  tag: 48ab97d832213bb0cb697b3a61768f2f56eaa2b5
  branch: cms/v%(version)s
  github_user: cms-externals
  build_type: "opt"
  pythonOnly: "no"
  enable_gpu: "0"
sources:
 - git+https://github.com/%(github_user)s/tensorflow.git?obj=%(branch)s/%(tag)s&export=tensorflow-%(version)s&output=/tensorflow-%(version)s.tgz
patches:
 - tensorflow-tf2xla-return-type.patch
 - tensorflow-llvm-raw-checksum.patch
build_requires:
 - tensorflow-sources-cache
 - bazel
 - java-env
 - git
 # The wheel step shells out to `patchelf`. cmsdist gets it from the build OS; here it
 # only exists in this package.
 - patchelf-bootstrap
requires:
 - Python
 - py-numpy
 - py-pybind11
 - py-mock
 - py-typing-extensions
 - py-keras-applications
 - py-keras-preprocessing
 - py-future
 - py-wrapt
 - py-gast
 - setuptools
 - py-cython
 - py-protobuf
 - py-astor
 - py-six
 - py-termcolor
 - py-absl-py
 - py-flatbuffers
 - py-astunparse
 - py-google-pasta
 - py-opt-einsum
 - py-packaging
 - py-requests
 - py-keras
 - py-h5py
 - py-ml_dtypes
 - py-grpcio
 - llvm
 - hwloc
 - py-psutil
 - py-lit
 - py-tblib
 - py-portpicker
 - eigen
 - protobuf
 - zlib
 - libpng
 - libjpeg-turbo
 - curl
 - giflib
 - sqlite
 - py-wheel
 - cuda
 - cudnn
 - grpc
 - abseil-cpp
 - flatbuffers
---
fetch_externals=no
#!include <tensorflow-build.file>
