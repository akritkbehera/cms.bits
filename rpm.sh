package: rpm
version: 4.20.1
variables:
 tag: 3bc2619996a4c2842d7b9c034e0b4be0866331b8
 branch: cms/rpm-%(version)s-release
 github_user: cms-externals
 github_repo: rpm-upstream
sources:
    - git://github.com/%(github_user)s/%(github_repo)s.git?obj=%(branch)s/%(tag)s&export=%(package)s-%(version)s&output=/%(package)s-%(version)s.tgz
    - https://raw.githubusercontent.com/cms-sw/cmsdist/a54393e7b3ee06a6885aefb747163e5583bad013/rpm-set_runpath.file
build_requires:
    - bootstrap-bundle
    - patchelf-bootstrap
    - CMake
    - gmake
    - gcc
    - zstd-bootstrap
    - xz-bootstrap
    - libarchive-bootstrap
env:
    RPM_CONFIGDIR: "%(root_dir)s/libx/rpm"
    RPM_POPTEXEC_PATH: "%(root_dir)s/bin"
    MAGIC: "%(root_dir)s/share/misc/magic.mgc"
    CMSPKG_RPM_OPTS: "--noplugins"
---
CMS_BITS_MARCH=$(gcc -dumpmachine)
export disable_rpm="yes"

tar -xzf "$SOURCEDIR/${SOURCE0}" \
    --strip-components=1 \
    -C "$BUILDDIR"

export PKG_CONFIG_PATH="$BOOTSTRAP_BUNDLE_ROOT/pkgconfig:/usr/share/pkgconfig:/usr/lib/pkgconfig:/usr/lib64/pkgconfig"
cmake -S "$BUILDDIR" -B "$BUILDDIR/build" \
  -DCMAKE_INSTALL_PREFIX="$INSTALLROOT" \
  -DCMAKE_BUILD_TYPE=Release \
  -DRPM_VENDOR=redhat \
  -DLUA_Debug=ON \
  -DCMAKE_SKIP_RPATH=ON \
  -DENABLE_CUTF8=OFF -DENABLE_NLS=ON -DENABLE_OPENMP=OFF \
  -DENABLE_PYTHON=OFF -DENABLE_WERROR=OFF \
  -DENABLE_SQLITE=ON -DENABLE_NDB=ON -DENABLE_BDB_RO=OFF \
  -DENABLE_TESTSUITE=OFF -DENABLE_ASAN=OFF -DENABLE_UBSAN=OFF \
  -DWITH_CAP=OFF -DWITH_ACL=OFF -DWITH_AUDIT=OFF \
  -DWITH_SEQUOIA=OFF -DWITH_SELINUX=OFF -DWITH_DBUS=OFF \
  -DWITH_OPENSSL=ON -DWITH_READLINE=ON -DWITH_ICONV=OFF \
  -DWITH_BZIP2=ON -DWITH_LIBDW=ON -DWITH_LIBELF=ON \
  -DWITH_ZSTD=ON -DWITH_LIBLZMA=ON -DWITH_DOXYGEN=OFF \
  -DBUILD_SHARED_LIBS=OFF \
  -DCMAKE_EXE_LINKER_FLAGS="-static-libgcc -static-libstdc++ -lbz2 -lz -llzma" \
  -DCMAKE_PREFIX_PATH="$BOOTSTRAP_BUNDLE_ROOT"
cmake --build "$BUILDDIR/build" ${JOBS:+--parallel "$JOBS"} -- VERBOSE=1
cmake --install "$BUILDDIR/build"

rm -rf $INSTALLROOT/share
rm -rf $INSTALLROOT/lib/pkgconfig

perl -p -i -e "s!:/etc/[^:]*!!g;
               s!~/[^:]*!!g" $INSTALLROOT/lib/rpm/rpmrc

# Patch RPM macros for compatibility with rpm 4.3.3
perl -p -i -e '
  s!^.buildroot!#%%buildroot!;
  s!^%%_dbpath.*lib/rpm!%%_dbpath '"$BITS_WORK_DIR"'/'"$ARCHITECTURE"'/'"$PKG_NAME"'/'"$PKG_VERSION-$PKG_REVISION"'/var/lib/rpm!;
  s!^(%%_host\s+.*-linux)$!$1-gnu!;
  s!^%%_repackage_dir.*/var/spool/repackage!%%_repackage_dir '"$BITS_WORK_DIR"'/'"$ARCHITECTURE"'/'"$PKG_NAME"'/'"$PKG_VERSION-$PKG_REVISION"'/var/spool/repackage!' "$INSTALLROOT/lib/rpm/macros"

# Removes any reference to /usr/lib/rpm in lib/rpm
perl -p -i -e 's|/usr/lib/rpm([^a-zA-Z])|'$INSTALLROOT'/libx/rpm$1|g' \
    $INSTALLROOT/lib/rpm/check-rpaths \
    $INSTALLROOT/lib/rpm/check-rpaths-worker \
    $INSTALLROOT/lib/rpm/find-debuginfo.sh \
    $INSTALLROOT/lib/rpm/rpmdb_loadcvt \
    $INSTALLROOT/lib/rpm/rpmrc \
    $INSTALLROOT/lib/rpm/find-provides \
    $INSTALLROOT/lib/rpm/find-requires

# Changes the shebang from /usr/bin/perl to /usr/bin/env perl
perl -p -i -e 's|^#[!]/usr/bin/perl(.*)|#!/usr/bin/env perl$1|' \
    $INSTALLROOT/lib/rpm/perl.prov \
    $INSTALLROOT/lib/rpm/perl.req \
    $INSTALLROOT/lib/rpm/tcl.req \
    $INSTALLROOT/lib/rpm/osgideps.pl

mkdir -p "$INSTALLROOT/var/spool/repackage"
perl -p -i -e "s|.[{]prefix[}]|$INSTALLROOT|g" $INSTALLROOT/lib/rpm/macros

#Disabled pythondist requirement checks; we use pip checks to make sure the dependencies are satisfied
perl -p -i -e 's|^%%__pythondist_requires.*|%%__pythondist_requires true|' $INSTALLROOT/lib/rpm/fileattrs/pythondist.attr

# Remove some of the path macros defined in macros since they could come from
# different places (e.g. from system or from macports) and this would lead to
# problems if a developer with macports builds a bootstrap package set.
for shellUtil in tar cat chgrp chmod chown cp file gpg id make mkdir mv pgp rm rsh sed ssh gzip cpio perl unzip patch grep bzip2 xz
    do
        perl -p -i -e "s|^%__$shellUtil\s(.*)|%__$shellUtil       $shellUtil|" $INSTALLROOT/lib/rpm/macros
    done

ln -sf rpm $INSTALLROOT/bin/rpmverify
ln -sf rpm $INSTALLROOT/bin/rpmquery

#rpath settings
#Copy bootstrap/patchelf lib
mv $INSTALLROOT/lib $INSTALLROOT/libx
cp -rf $BOOTSTRAP_BUNDLE_ROOT/bin/* $INSTALLROOT/bin
cp -f $PATCHELF_BOOTSTRAP_ROOT/bin/patchelf $INSTALLROOT/bin
cp $SOURCEDIR/$SOURCE1 $INSTALLROOT/bin/set_runpath
chmod +x $INSTALLROOT/bin/set_runpath
#Copy bootstrap share/lib
cp -rf $BOOTSTRAP_BUNDLE_ROOT/share $INSTALLROOT/share
cp -rf $BOOTSTRAP_BUNDLE_ROOT/lib/* $INSTALLROOT/libx

if [ "$(uname)" = "Darwin" ]; then
    dynamic_path_var="DYLD_FALLBACK_LIBRARY_PATH"
    dynamic_lib_ext="dylib"
else
    dynamic_path_var="LD_LIBRARY_PATH"
    dynamic_lib_ext="so"
fi
MAGIC=$INSTALLROOT/share/misc/magic.mgc \
LD_LIBRARY_PATH="$INSTALLROOT/libx" \
PATH="$INSTALLROOT/bin:${PATH}" \
$INSTALLROOT/bin/set_runpath \
  --prefix "$WORK_DIR/$ARCHITECTURE" \
  --package "$INSTALLROOT" \
  --force-rpath \
  --rpath '$ORIGIN:$ORIGIN/..:$ORIGIN/../lib64:$ORIGIN/../libx' \
  --jobs "${JOBS:-1}"

MAGIC="$INSTALLROOT/share/misc/magic.mgc" \
LD_LIBRARY_PATH="$INSTALLROOT/libx" PATH="$INSTALLROOT/bin:$PATH" \
  "$INSTALLROOT/bin/set_runpath" --prefix "$WORK_DIR/$ARCHITECTURE" \
  --package "$INSTALLROOT" -M libx/rpm --force-rpath \
  --rpath '$ORIGIN:$ORIGIN/../../lib64:$ORIGIN/../../libx' --jobs "${JOBS:-1}"

#Create lib/rpm
mkdir -p $INSTALLROOT/lib
for d in lua rpm rpm-plugins ; do ln -sf ../libx/$d $INSTALLROOT/lib/$d ; done
