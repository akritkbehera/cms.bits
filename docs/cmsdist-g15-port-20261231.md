# GCC15 port from cmsdist

Compared cmsdist HEAD `42e2f85f6` on `IB/CMSSW_20_1_X/master` with
`a54393e7b3ee06a6885aefb747163e5583bad013` on `IB/CMSSW_20_1_X/g15`.
The cmsdist master checkout and its local CUDA-flags edit were preserved.

## Ported

- GCC 15.3.1, without the two GCC14 backports. The initial g15 commit was
  `86d54fabcff9f14350c26ad90f420b87c1e08c72`; the subsequent g15_el10 comparison
  updates it to `4619c404502224412822831dad0d5d5c244cd4b6`.
- GCC prerequisites: MPFR 4.2.2, zlib 1.3.2, zstd 1.5.7, binutils 2.46.0,
  elfutils 0.194 and m4 1.4.20; `_DEFAULT_SOURCE` for zlib.
- gRPC 1.83.1 and the common OpenSSL-no-engine patch, shared with py-grpcio.
- log4cplus 2.1.2 with undecorated library naming; DIP 6.6.2 without the old log4cplusS rewrite.
- Added the missing DQMGUI recipe using cms-sw/dqmgui commit
  `b2eea088cd6db258da391db3fecd916ace6ac0c9`; ROOT ABI changes are tracked by its dependency hash.
- An explicit C++ standard for fasthadd, CMake libzmq selection for pyzmq,
  and DISABLE_SSE2 for PyTables.
- bootstrap-bundle 5.0 with pkg-config metadata and the additional static archives;
  file-bootstrap 5.45 static build; sqlite-bootstrap using gcc; RPM 4.20.1 CMake build,
  plugin-disabling environment, host-triplet and runpath updates.
- bootstrap-driver's version is 43.0. Its existing bits recipe is a metadata-only stub;
  it does not implement cmsdist's OS package installation/seed management.
- SCRAM DIP/log4cplus XMLs are pinned via tools commit
  `2a624e7f8b686aafd6994f9c4c7a26bbc206d602` on the matching tools fork branch.
- The architecture-specific default deployment paths use `el9_amd64_gcc15`.

## Already covered or outside the bits build path

- Matplotlib already declares `patchelf-bootstrap`; no extra dependency is needed.
- DIP already uses a public mirror of the same source commit and has the required
  JNI configuration fixes. Keep that source transport.
- The added bazel-gcc14, llvm-gcc15, miopen-gcc15 and tensorflow-ducc-gcc15 patch
  files are not referenced by recipes on the compared g15 branch. MIOpen's active
  patch set already matches; Bazel uses the upstream binary. Do not apply unused patches.
- system/cmsdist_packages.py and system/rpm.spec implement cmsdist's system-tool
  override mechanism, not bits' provider interface; they were not copied as generators.
- The bootstrap-driver's Fedora/EL10/RISC-V system-package seed rules have no
  implementation in its current bits stub and were not transplanted into it.

## Validation

Recipe YAML and templated shell syntax, tool XML parsing, dependency resolution,
source/patch checksum generation, and patch applicability are checked separately.
No GCC15 compiler bootstrap or complete CMSSW build has been run.
