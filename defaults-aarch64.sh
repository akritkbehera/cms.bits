package: defaults-aarch64
version: vCMS
valid_defaults_exempt: true
variables:
  default_microarch_name: armv8-a
  min_microarch_name: armv8-a
  override_microarch_name: ""
  without_rocm: "1"
disable:
  - tkonlinesw
  - oracle
  - icx
  - intel-vtune
  - ruff
  - cmsmon-tools
  - dip
  - rocm
  - hipcc-parallel
  - aotriton
  - py-torch-rocm
---
