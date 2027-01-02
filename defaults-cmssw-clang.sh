package: defaults-cmssw-clang
version: vCMS
valid_defaults_exempt: true
variables:
  cmssw_release: "CMSSW_20_1_CLANG_X"
  cmssw_branch: "CMSSW_20_1_X"
  scram_compiler: llvm
  extra_tools: "llvm-cxxcompiler llvm-f77compiler llvm-ccompiler"
  enable_lto: "0"
  lto_build_flags: ""
---
