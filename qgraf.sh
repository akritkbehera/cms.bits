package: qgraf
version: 3.4.2
auto_extract: false
sources:
 - http://anonymous:anonymous@qgraf.tecnico.ulisboa.pt/v3.4/qgraf-%(version)s.tgz
requires:
 - gcc
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    -C "$BUILDDIR"
FC="$(which gfortran)"
${FC} qgraf*.f -o qgraf -O2
mkdir $INSTALLROOT/bin
cp qgraf $INSTALLROOT/bin
