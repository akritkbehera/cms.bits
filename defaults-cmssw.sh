package: defaults-cmssw
version: vCMS
valid_defaults_exempt: true
variables:
  cmssw_release: "CMSSW_20_1_X"
  scram_tools_tag: "6266dfe2f8a88ff5f1f836dac167a8ab16d20659"
  srctree:       src
  bootstrapfile: config/bootsrc.xml
  scram_compiler:   gcc
  buildtarget:      release-build
  enable_biglib:    "1"
  remove_tools:     ""
  compile_options:  ""
  nolibchecks:      ""
  release_usercxxflags: ""
  release_userldflags:  ""
  gpu_types:                     "cuda rocm"
  ignore_compile_errors:  ""
  prebuildtarget:         ""
  additionalBuildTarget0: ""
  postbuildtarget:        ""
  configtag:     V09-11-04
  skipreqtools:     jcompiler rivet2 opencl opencl-cpp intel-vtune icx-cxxcompiler icx-ccompiler icx-f77compiler mpich
  extra_tools:      ""
  usercxxflags:     ""
  # --- GPU ---
  gpu_backend_specific_packages: ""
  cuda_gcc_support:              "true"
  # --- Debug / profiling ---
  subpackageDebug:        "0"
  saveDeps:               ""
  runGlimpse:             ""
  enable_frame_pointer:   "1"
  enable_lto:             "1"
  lto_build_flags:        "-flto=auto -fipa-icf -flto-odr-type-merging -fno-fat-lto-objects -Wodr"
---
