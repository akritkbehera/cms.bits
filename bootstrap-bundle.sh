package: bootstrap-bundle
version: "5.0"
build_requires:
  - gcc
  - sqlite-bootstrap
  - zstd-bootstrap
  - lua-bootstrap
  - file-bootstrap
  - xz-bootstrap
  - libarchive-bootstrap
---
libdir="lib64"
soname="so"
if [[ "$(uname -s)" == "Darwin" ]]; then
    soname="dylib"
fi
USE_SYSTEM_GCC="${use_system_gcc:-0}"

mkdir -p "${INSTALLROOT}"/{bin,lib,include,share,tmp,etc/profile.d,pkgconfig}
BUILD_REQUIRED_TOOLS="ZSTD_BOOTSTRAP_ROOT SQLITE_BOOTSTRAP_ROOT LUA_BOOTSTRAP_ROOT FILE_BOOTSTRAP_ROOT XZ_BOOTSTRAP_ROOT LIBARCHIVE_BOOTSTRAP_ROOT"
write_pc() {
  local file="$1" name="$2" version="$3" libs="$4"
  cat > "$INSTALLROOT/pkgconfig/$file.pc" <<EOF_PC
prefix=$INSTALLROOT
exec_prefix=\${prefix}
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: $name
Description: CMS bootstrap $name
Version: $version
Libs: -L\${libdir} $libs
Cflags: -I\${includedir}
EOF_PC
}
for var in ${BUILD_REQUIRED_TOOLS}; do
  toolbase="${!var}"
  version_var="${var%_ROOT}_VERSION"
  version="${!version_var}"
  case "$var" in
    ZSTD_BOOTSTRAP_ROOT) write_pc libzstd zstd "$version" -lzstd ;;
    SQLITE_BOOTSTRAP_ROOT) write_pc sqlite3 SQLite "$version" -lsqlite3 ;;
    LUA_BOOTSTRAP_ROOT) write_pc lua lua "$version" -llua ;;
    FILE_BOOTSTRAP_ROOT) write_pc file file "$version" -lmagic ;;
    XZ_BOOTSTRAP_ROOT) write_pc liblzma liblzma "$version" -llzma ;;
    LIBARCHIVE_BOOTSTRAP_ROOT) write_pc libarchive libarchive "$version" -larchive ;;
  esac
  for sdir in bin lib include; do
    src="${toolbase}/${sdir}"
    dest="${INSTALLROOT}/${sdir}"
    [ -d "${src}" ] || continue
    mkdir -p "${dest}"
    rsync -a --links --ignore-existing "${src}/" "${dest}/"
  done
done
write_pc libdw libdw 0.0 -ldw
write_pc libelf libelf 0.0 -lelf
mkdir -p "${INSTALLROOT}/share/misc"
cp ${FILE_BOOTSTRAP_ROOT}/share/misc/magic.mgc  ${INSTALLROOT}/share/misc/magic.mgc
rm -f ${INSTALLROOT}/bin/xml2-config ${INSTALLROOT}/lib/xml2Conf.sh

if [ "$USE_SYSTEM_GCC" != 1 ]; then
    if [[ "$(uname -s)" == "Darwin" ]]; then
        cp -P $GCC_ROOT/lib/lib{stdc++,gcc_s}*.${soname} ${INSTALLROOT}/lib
    else
        cp -P $GCC_ROOT/${libdir}/lib{stdc++,gcc_s}.${soname}* ${INSTALLROOT}/lib
        cp -P $GCC_ROOT/lib/libelf.${soname}* ${INSTALLROOT}/lib
        cp -P $GCC_ROOT/lib/libelf-*.${soname} ${INSTALLROOT}/lib
        cp -P $GCC_ROOT/lib/libdw.${soname}* ${INSTALLROOT}/lib
        cp -P $GCC_ROOT/lib/libdw-*.${soname} ${INSTALLROOT}/lib
        cp -P $GCC_ROOT/bin/readelf ${INSTALLROOT}/bin
    fi
fi
find ${INSTALLROOT}/lib -type f | xargs chmod 0755

mv ${INSTALLROOT}/lib/lib{lua,archive,zstd,lzma,magic}.a ${INSTALLROOT}/tmp
rm -f ${INSTALLROOT}/lib/*.{l,}a
mv ${INSTALLROOT}/tmp/lib* ${INSTALLROOT}/lib/
rm -rf ${INSTALLROOT}/tmp
