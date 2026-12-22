package: tensorflow-sources
version: "2.22.0"
variables:
  tag: 148ba4b41a108a9278cbf985bbe16dd305cd95f8
  branch: cms/v%(version)s-xla-tf
  github_user: cms-externals
  build_type: "opt"
  pythonOnly: "no"
  enable_gpu: "0"
sources:
 - git+https://github.com/%(github_user)s/tensorflow.git?obj=%(branch)s/%(tag)s&export=tensorflow-%(version)s&output=/tensorflow-%(version)s.tgz
patches:
 - tensorflow-tf2xla-return-type.patch
build_requires:
 - tensorflow-sources-cache
 - tensorflow-llvm
 - xla-tf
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
tf_stage=tensorflow-sources
#!include <tensorflow-build.file>
