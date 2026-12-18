package: ktjet
version: "1.06"
sources:
 - https://s3.cern.ch/bitsrep/SOURCES/cache/99/99e7f1ac0b1a43f57a6d07b0797f3288/KtJet-%(version)s.tar.gz
patches:
 - ktjet-1.0.6-nobanner.patch
requires:
 - clhep
 - gcc
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

patch -p1 <$SOURCEDIR/$PATCH0

CPPFLAGS=" -DKTDOUBLEPRECISION -fPIC" ./configure --with-clhep=$CLHEP_ROOT --prefix=$INSTALLROOT

make install
