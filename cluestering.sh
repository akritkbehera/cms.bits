package: CLUEstering
version: 2.14.3-aebfb52
variables:
  commit: aebfb526ce00b5dbf678c4df02b3c4ef82f1c0cd
sources:
  - git+https://gitlab.cern.ch/kalos/CLUEstering.git?obj=main/%(commit)s&export=CLUEstering-%(version)s&output=/CLUEstering-%(version)s-%(commit)s.tgz
requires:
  - alpaka
  - boost
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

mkdir -p "$INSTALLROOT/include"
cp -ar include "$INSTALLROOT/"
