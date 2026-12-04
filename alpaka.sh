package: alpaka
version: 2.2.0
variables:
  git_commit: e705ec991d8b0f4c2e57e984a0970c7b15fd0a49
sources:
 - https://github.com/alpaka-group/%(package)s/archive/%(git_commit)s.tar.gz
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

cp -ar include $INSTALLROOT/include
