#!/bin/bash
# Prepare a kernel tree, or build the Debian packages from it, for one architecture.
#
# Usage: kernel.sh prepare|build <amd64|arm64> <kernel tree>
#
# prepare: apply the patches and the configuration.
# build:   build the packages. Set KDEB_PKGVERSION, KDEB_SOURCENAME and KDEB_CHANGELOG_DIST first.
set -euo pipefail

cmd=$1
target=$2
tree=$3
top=$(cd "$(dirname "$0")/.." && pwd)

case $target in
amd64)
	export ARCH=x86
	cross=x86_64-linux-gnu-
	;;
arm64)
	export ARCH=arm64
	cross=aarch64-linux-gnu-
	;;
*)
	echo "Unknown architecture: $target" >&2
	exit 1
	;;
esac
if [ "$(dpkg --print-architecture)" != "$target" ]; then
	export CROSS_COMPILE=$cross
fi

cd "$tree"
case $cmd in
prepare)
	for p in "$top"/patches/all/*.patch "$top/patches/$target"/*.patch; do
		[ -e "$p" ] || continue
		echo "Apply ${p#"$top"/}"
		patch -p1 --batch --forward --fuzz=0 < "$p"
	done
	cp "$top/config/$target.config" .config
	make olddefconfig
	diff -u "$top/config/$target.config" .config > "../config-$target.diff" || true
	echo "Kernel release: $(make -s kernelrelease)"
	;;
build)
	# Skip the debug symbol package: it is large and few users need it.
	make -j"$(nproc)" bindeb-pkg DPKG_FLAGS="-Ppkg.${KDEB_SOURCENAME}.nokerneldbg"
	;;
*)
	echo "Unknown command: $cmd" >&2
	exit 1
	;;
esac
