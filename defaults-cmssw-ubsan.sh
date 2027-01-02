package: defaults-cmssw-ubsan
version: vCMS
valid_defaults_exempt: true
variables:
  cmssw_release: "CMSSW_20_1_UBSAN_X"
  cmssw_branch: "CMSSW_20_1_X"
  scram_compiler: gcc
  extra_tools: ""
  enable_lto: "0"
  lto_build_flags: ""
  release_usercxxflags: "-g"
---
