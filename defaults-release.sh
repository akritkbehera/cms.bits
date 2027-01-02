package: defaults-release
version: vCMS
variables:
  cms_cxx_std: "23"
  cms_build_type: "Release"
  override_microarch_name: "x86-64-v2"
  default_microarch_name: "x86-64-v3"
  min_microarch_name: "x86-64-v2"
  vectorized_packages: ""
  vectorization_supported_packages: "fastjet tensorflow tensorflow-xla-runtime OpenBlas rivet gbl lwtnn opencv pytorch ucx"
  vectorization_enabled_packages: "fastjet OpenBLAS rivet gbl lwtnn opencv ucx tensorflow tensorflow-xla-runtime"
  vectorization_supported_targets: "x86-64-v2 x86-64-v3 x86-64-v4"
  vectorization_default_target: "%(override_microarch_name)s"
  lto_build_flags: ""
  without_rocm: ""
env:
  CXXSTD: '23'
  DCMAKE_BUILD_TYPE: 'Release'
package_family:
  default: external
  lcg:
    - ROOT
    - SCRAMV1
  cms:
    - coral*
    - data-*
    - cms*
    - crab*
    - cmssw*
    - CMSSW*
auto_patch: false
auto_extract: false
hook:
  POST_INSTALL: runtime-setup,check_dependencies,generate_module
revision_policy: "hash"
system:
  fetch_cache: cms
  prefix: "/cvmfs"
  install_dir: "/home/akbehera/Desktop/x86-64/sw/el9_amd64_gcc15"
  module_dir: "/home/akbehera/Desktop/x86-64/sw/MODULES/el9_amd64_gcc15"
---
