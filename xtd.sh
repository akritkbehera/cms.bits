package: xtd
version: 1c7b7f98eb9975dbdf06de4f0cf36142fbcbc501
variables:
  git_commit: "%(version)s"
sources:
  - https://github.com/cms-patatrack/xtd/archive/%(git_commit)s.tar.gz
requires:
  - gcc
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

mkdir -p "$INSTALLROOT"
cp -ar LICENSE   "$INSTALLROOT/LICENSE"
cp -ar README.md "$INSTALLROOT/README.md"
cp -ar include   "$INSTALLROOT/include"
