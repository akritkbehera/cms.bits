package: dqmgui
version: "1.0.1"
variables:
  tag: b2eea088cd6db258da391db3fecd916ace6ac0c9
  branch: cms/v%(version)s
sources:
  - https://github.com/cms-sw/dqmgui/archive/%(tag)s.tar.gz
build_requires:
  - gmake
requires:
  - gcc
  - ROOT
  - boost
  - Python
  - py-aiohttp
  - py-aiosqlite
  - py-async-lru
  - py-contextvars
prepend_path:
  PYTHONPATH: "$DQMGUI_ROOT/${PYTHON3_LIB_SITE_PACKAGES}"
---
tar -xzf "$SOURCEDIR/$SOURCE0" --strip-components=1 -C "$BUILDDIR"
gmake ${JOBS:+-j$JOBS} all ROOT_ROOT="$ROOT_ROOT" BOOST_ROOT="$BOOST_ROOT"
rm -rf "$BUILDDIR/objs"
rsync -a "$BUILDDIR/" "$INSTALLROOT/"
rm -rf "$INSTALLROOT/src" "$INSTALLROOT/plugins"
