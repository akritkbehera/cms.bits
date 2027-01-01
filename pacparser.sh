package: pacparser
version: 1.5.0
sources:
 - https://github.com/manugarg/pacparser/archive/refs/tags/v%(version)s.tar.gz
patches:
 - pacparser-pymod-install.patch
build_requires:
 - setuptools
requires:
 - Python
 - gcc
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

patch -p1 -s -i "$SOURCEDIR/$PATCH0"

# The release archive must not inherit a version from the enclosing Git checkout.
export GIT_CEILING_DIRECTORIES="$BUILDDIR"
printf 'VERSION=%s\n' "$PKGVERSION" > src/version.mk

CFLAGS='-pthread' make -C src all pymod \
  PREFIX=$INSTALLROOT \
  PYTHON=$(which python3)

make -C src install install-pymod \
  PREFIX=$INSTALLROOT \
  PYTHON=$(which python3) \
  EXTRA_ARGS="--prefix=$INSTALLROOT"

find $INSTALLROOT/lib -type f | xargs chmod 0755
