package: xla-tf
version: "2.22.0"
variables:
  tag: 148ba4b41a108a9278cbf985bbe16dd305cd95f8
  branch: cms/v%(version)s-xla-tf
  github_user: cms-externals
  enable_gpu: "0"
sources:
 - git+https://github.com/%(github_user)s/tensorflow.git?obj=%(branch)s/%(tag)s&export=tensorflow-%(version)s&output=/tensorflow-%(version)s.tgz
patches:
 - tensorflow-tf2xla-return-type.patch
build_requires:
 - tensorflow-sources-cache
 - tensorflow-llvm
 - bazel
 - java-env
 - git
 - patchelf-bootstrap
requires:
 - Python
 - py-numpy
 - py-pybind11
 - llvm
 - hwloc
 - eigen
 - zlib
 - libpng
 - libjpeg-turbo
 - curl
 - giflib
 - sqlite
 - grpc
 - flatbuffers
 - zstd
---
fetch_externals=no
tf_stage=xla-tf
#!include <tensorflow-build.file>
