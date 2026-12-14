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
export SCCACHE_IDLE_TIMEOUT=0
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

_sccache_log="$WORK_DIR/LOGS/sccache.log"
mkdir -p -- "$WORK_DIR/LOGS" || return 1
# sccache 0.21 returns synthetic stats when no server is listening.
_sccache_server_connected() {
  "$_sccache_bin" --show-stats --stats-format=json 2>/dev/null |
    grep -E '"effective_cache_mode":"[^"]+"' >/dev/null
}
if _sccache_server_connected && _sccache_stats=$("$_sccache_bin" --show-stats 2>/dev/null); then
  if grep -q 'Cache location .*s3, name: bitsrep' <<< "$_sccache_stats"; then
    echo "Reusing the running sccache server configured for bitsrep"
    unset _sccache_stats _sccache_log _sccache_root _sccache_bin
    return 0
  fi
  echo "An sccache server is already running with a different cache backend:" >&2
  grep 'Cache location' <<< "$_sccache_stats" >&2
  unset _sccache_stats
  return 1
fi
unset _sccache_stats
TMPDIR=/tmp SCCACHE_IDLE_TIMEOUT=0 SCCACHE_START_SERVER=1 SCCACHE_NO_DAEMON=1 \
  SCCACHE_LOG="${SCCACHE_LOG:-info}" "$_sccache_bin" >>"$_sccache_log" 2>&1 </dev/null &
SCCACHE_SERVER_PID=$!

_sccache_ready=0
for _sccache_attempt in {1..50}; do
  if ! kill -0 "$SCCACHE_SERVER_PID" 2>/dev/null; then
    break
  fi
  if _sccache_server_connected && "$_sccache_bin" --show-stats 2>/dev/null | grep -q 'Cache location .*s3, name: bitsrep'; then
    _sccache_ready=1
    break
  fi
  sleep 0.2
done
if [ "$_sccache_ready" = 0 ] || ! kill -0 "$SCCACHE_SERVER_PID" 2>/dev/null; then
  kill "$SCCACHE_SERVER_PID" 2>/dev/null || true
  wait "$SCCACHE_SERVER_PID" 2>/dev/null || true
  echo "sccache failed to start; see $_sccache_log" >&2
  return 1
fi
trap 'kill "$SCCACHE_SERVER_PID" 2>/dev/null || true; wait "$SCCACHE_SERVER_PID" 2>/dev/null || true' EXIT
unset _sccache_log _sccache_attempt _sccache_ready
unset _sccache_root _sccache_bin
STARTUP_SCCACHE_EOF
chmod 0755 "$WORK_DIR/startup-sccache"
