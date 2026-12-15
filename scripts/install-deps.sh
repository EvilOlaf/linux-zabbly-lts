#!/bin/bash
# Install the build dependencies in a Debian or Ubuntu build container on an amd64 host.
#
# Usage: install-deps.sh <amd64|arm64>
#
# /var/cache/apt/archives and /var/lib/apt/lists can be volumes that more jobs share.
# A lock on the archive volume lets only one job at a time use apt.
set -euo pipefail

target=$1
. /etc/os-release

# Keep the downloaded packages in the archive directory.
rm -f /etc/apt/apt.conf.d/docker-clean

# Configure the same package sources for all targets.
# Then all jobs of one distribution can share the package lists.
dpkg --add-architecture arm64
if [ "$ID" = ubuntu ] && [ ! -e /etc/apt/sources.list.d/ubuntu-ports.sources ]; then
	# Ubuntu serves arm64 packages from ports.ubuntu.com.
	sed -i '/^Types:/a Architectures: amd64' /etc/apt/sources.list.d/ubuntu.sources
	cat > /etc/apt/sources.list.d/ubuntu-ports.sources <<-EOF
	Types: deb
	URIs: http://ports.ubuntu.com/ubuntu-ports/
	Suites: $VERSION_CODENAME $VERSION_CODENAME-updates $VERSION_CODENAME-security
	Components: main universe
	Architectures: arm64
	Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
	EOF
fi

packages=(bc bison build-essential ca-certificates cpio debhelper dpkg-dev flex gh git kmod
	libdw-dev libelf-dev libssl-dev pahole python3 rsync xz-utils zstd)
if [ "$target" = arm64 ]; then
	packages+=(crossbuild-essential-arm64 libssl-dev:arm64)
fi

install() {
	apt-get update &&
		DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends "${packages[@]}"
}

mkdir -p /var/cache/apt/archives
(
	flock 9
	if ! install; then
		# An interrupted job can leave a broken package list on the shared volume.
		# apt does not download an unchanged list again, so remove all lists.
		echo "Retry with new package lists"
		rm -rf /var/lib/apt/lists/*
		install
	fi
	apt-get autoclean
) 9> /var/cache/apt/archives/ci.lock
