package: defaults-vectorization
version: vCMS
valid_defaults_exempt: true
variables:
  vectorization_enabled: true
  vectorization_supported_packages: "fastjet tensorflow-sources tensorflow tensorflow-xla-runtime OpenBlas rivet gbl lwtnn opencv pytorch ucx"
  vectorization_enabled_packages: "fastjet OpenBLAS rivet gbl lwtnn opencv ucx tensorflow-sources tensorflow tensorflow-xla-runtime"
  vectorization_supported_targets: "x86-64-v2 x86-64-v3 x86-64-v4"
  package_vectorization: "%(override_microarch_name)s %(default_microarch_name)s"
  scram_target_default: "auto"
  vectorization_default_target: "%(default_microarch_name)s"
---
