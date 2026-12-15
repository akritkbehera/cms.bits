package: sccache
version: "0.21.0"
variables:
  x86_64_src: x86_64
  aarch64_src: aarch64
  selected_src: "%%(%(platform_machine)s_src)s"
sources:
  - https://github.com/mozilla/sccache/releases/download/v%(version)s/sccache-v%(version)s-%(selected_src)s-unknown-linux-musl.tar.gz
  - file://sccache/config.toml
---
set -eu

tar -xzf "$SOURCEDIR/${SOURCE0}" \
  --strip-components=1 \
  -C "$BUILDDIR"

install -d "$INSTALLROOT/bin"
install -m 0755 "$BUILDDIR/sccache" "$INSTALLROOT/bin/sccache.real"
cat > "$INSTALLROOT/bin/sccache" <<'SCCACHE_WRAPPER'
#!/bin/sh
# Keep sccache's startup socket out of long, hash-specific build directories.
TMPDIR=/tmp exec "$(dirname "$0")/sccache.real" "$@"
SCCACHE_WRAPPER
chmod 0755 "$INSTALLROOT/bin/sccache"
install -D -m 0644 "$SOURCEDIR/${SOURCE1}" \
  "$INSTALLROOT/etc/sccache/config.toml"

cat > "$INSTALLROOT/etc/profile.d/post-relocate.sh" <<'POST_RELOCATE'
#!/bin/bash
set -eu
# PP is the installed package path exported by bits' relocate-me.sh.
sccache_bin="$(dirname "$WORK_DIR/$PP")/latest/bin"
{
  printf 'export PATH=%q:"$PATH"\n' "$sccache_bin"
  printf 'export CMAKE_C_COMPILER_LAUNCHER=%q\n' "$sccache_bin/sccache"
  printf 'export CMAKE_CXX_COMPILER_LAUNCHER=%q\n' "$sccache_bin/sccache"
  printf 'export CMAKE_HIP_COMPILER_LAUNCHER=%q\n' "$sccache_bin/sccache"
  printf 'export CMAKE_CUDA_COMPILER_LAUNCHER=%q\n' "$sccache_bin/sccache"
} > "$WORK_DIR/sccache.sh"
POST_RELOCATE
