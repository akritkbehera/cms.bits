package: fastjet-contrib
version: "1.105"
variables:
  tag: 1ba8a97ad2d64aaf9768f3b0a2dbb4168f11bd40
  branch: cms/v%%(version)s
  github_user: cms-externals
sources:
- git+https://github.com/%(github_user)s/%(package)s.git?obj=%(branch)s/%(tag)s&export=%(package)s-%(version)s&output=/%(package)s-%(version)s.tgz
requires:
 - gcc
 - fastjet
---
tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

./configure --prefix=$INSTALLROOT --fastjet-config=${FASTJET_ROOT}/bin/fastjet-config CXXFLAGS="-I${FASTJET_ROOT}/include"

make
make check
make install
make fragile-shared
make fragile-shared-install
find $INSTALLROOT/lib -type f | xargs chmod 0755
