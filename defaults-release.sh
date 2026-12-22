package: defaults-release
version: vCMS
variables:
  cms_cxx_std: "23"
  cms_build_type: "Release"
  override_microarch_name: "x86-64-v2"
  default_microarch_name: "x86-64-v3"
  min_microarch_name: "x86-64-v2"
  vectorized_packages: ""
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
  install_dir: "/home/akbehera/Desktop/x86-64/sw/el9_amd64_gcc14"
  module_dir: "/home/akbehera/Desktop/x86-64/sw/MODULES/el9_amd64_gcc14"
---
