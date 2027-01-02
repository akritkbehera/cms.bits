package: defaults-cmssw-dbg
version: vCMS
valid_defaults_exempt: true
variables:
  cmssw_release: "CMSSW_20_1_DBG_X"
  cmssw_branch: "CMSSW_20_1_X"
  scram_compiler: gcc
  extra_tools: ""
  release_usercxxflags: "-g -DEDM_ML_DEBUG"
overrides:
  herwig7:
    variables:
      herwig_configure_options: "--enable-shared --disable-static --enable-debug"
---
