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
force_rebuild: true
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
# Source this before the build so its environment is available to SCRAM.
if [ "${BASH_SOURCE[0]}" = "$0" ]; then
  echo "Source this file instead: source $0" >&2
  exit 2
fi
[ -n "${WORK_DIR:-}" ] || { echo "WORK_DIR must point to the bits work directory" >&2; return 1; }
[ -n "${ARCHITECTURE:-}" ] || { echo "ARCHITECTURE must be set" >&2; return 1; }

_sccache_root="$WORK_DIR/$ARCHITECTURE/external/sccache/latest"
_sccache_bin="$_sccache_root/bin/sccache"
[ -x "$_sccache_bin" ] || { echo "sccache executable not found under $_sccache_root" >&2; return 1; }

export SCCACHE_CONF="$_sccache_root/etc/sccache/config.toml"
export SCCACHE_REGION="${SCCACHE_REGION:-us-east-1}"
if [ -z "${AWS_SHARED_CREDENTIALS_FILE:-}" ]; then
  if [ -r "${WORKSPACE:-$WORK_DIR}/.aws-credentials" ]; then
    export AWS_SHARED_CREDENTIALS_FILE="${WORKSPACE:-$WORK_DIR}/.aws-credentials"
  elif [ -r "$HOME/.aws/credentials" ]; then
    export AWS_SHARED_CREDENTIALS_FILE="$HOME/.aws/credentials"
  else
    echo "AWS credentials not found; set AWS_SHARED_CREDENTIALS_FILE or create $HOME/.aws/credentials" >&2
    return 1
  fi
fi
[ -r "$AWS_SHARED_CREDENTIALS_FILE" ] || { echo "AWS credentials file not readable: $AWS_SHARED_CREDENTIALS_FILE" >&2; return 1; }

"$_sccache_bin" --start-server || return 1
unset _sccache_root _sccache_bin
STARTUP_SCCACHE_EOF
chmod 0755 "$WORK_DIR/startup-sccache"
