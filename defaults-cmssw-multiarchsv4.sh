package: defaults-cmssw-multiarchsv4
version: vCMS
valid_defaults_exempt: true
variables:
  cmssw_release: "CMSSW_20_1_MULTIARCHSV4_X"
  cmssw_branch: "CMSSW_20_1_X"
  scram_compiler: gcc
  extra_tools: ""
  vectorization_enabled: true
  package_vectorization: "%(override_microarch_name)s x86-64-v4"
  scram_target_default: auto
---
