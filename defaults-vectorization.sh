package: defaults-vectorization
version: vCMS
valid_defaults_exempt: true
variables:
  vectorization_enabled: true
  package_vectorization: "%(override_microarch_name)s %(default_microarch_name)s"
  scram_target_default: "auto"
---
