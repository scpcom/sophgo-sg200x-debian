#!/bin/bash -e
srcdir=$(pwd)
pkgdir=$srcdir/out

. $srcdir/../pikvm-packages/packages/kvmd/PKGBUILD

[ -e "kvmd-$pkgver" ] || ln -s . "kvmd-$pkgver"

build
package_kvmd
package_kvmd-platform-nanokvm-pro

echo OK
