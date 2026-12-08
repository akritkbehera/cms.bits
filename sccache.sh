package: sccache
version: "0.21.0"
variables:
  x86_64_src: x86_64
  aarch64_src: aarch64
  selected_src: "%%(%(platform_machine)s_src)s"
sources:
  - https://github.com/mozilla/sccache/releases/download/v%(version)s/sccache-v%(version)s-%(selected_src)s-unknown-linux-musl.tar.gz
  - file://sccache/config.toml
requires:
  - rust
---
set -eu

tar -xzf "$SOURCEDIR/${SOURCE0}" \
  --strip-components=1 \
  -C "$BUILDDIR"

install -d "$INSTALLROOT/bin"
install -m 0755 "$BUILDDIR/sccache" "$INSTALLROOT/bin/sccache"
install -D -m 0644 "$SOURCEDIR/${SOURCE1}" \
  "$INSTALLROOT/etc/sccache/config.toml"

cat > "$WORK_DIR/startup-sccache" <<'STARTUP_SCCACHE_EOF'
# Source this after Jenkins has created the AWS credentials file.
: "${WORK_DIR:?WORK_DIR must point to the bits work directory}"
: "${ARCHITECTURE:?ARCHITECTURE must be set}"

_sccache_bin=
for _candidate in "$WORK_DIR/$ARCHITECTURE"/external/sccache/*/bin/sccache; do
  [ -x "$_candidate" ] || continue
  _sccache_bin=$_candidate
  break
done
[ -n "$_sccache_bin" ] || { echo "sccache executable not found under $WORK_DIR/$ARCHITECTURE/external/sccache" >&2; return 1; }

export SCCACHE_CONF="$(dirname "$(dirname "$_sccache_bin")")/etc/sccache/config.toml"
export SCCACHE_REGION="${SCCACHE_REGION:-us-east-1}"
export AWS_SHARED_CREDENTIALS_FILE="${AWS_SHARED_CREDENTIALS_FILE:-${WORKSPACE:-$WORK_DIR}/.aws-credentials}"
[ -r "$AWS_SHARED_CREDENTIALS_FILE" ] || { echo "AWS credentials file not readable: $AWS_SHARED_CREDENTIALS_FILE" >&2; return 1; }

"$_sccache_bin" --start-server
unset _candidate _sccache_bin
STARTUP_SCCACHE_EOF
chmod 0755 "$WORK_DIR/startup-sccache"
