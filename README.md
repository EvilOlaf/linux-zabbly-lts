# linux-zabbly-lts

Debian packages of the Linux 7.3.y stable kernel for amd64 and arm64.
The packages use the patches and the configuration of the [Zabbly kernel](https://github.com/zabbly/linux) 7.3.8.
Zabbly moves to each new kernel release. This repository stays on 7.3.y.

> [!WARNING]
> All packages are untested. A successful build is the only check.

## Contents

- `patches/all/`: patches for all architectures.
- `patches/<arch>/`: patches for one architecture.
  The build applies `all` first, then the architecture, each in file name order.
- `config/<arch>.config`: kernel configuration from Zabbly 7.3.8.
- `scripts/install-deps.sh`: installs the build dependencies in the build container.
- `scripts/kernel.sh`: applies the patches and the configuration, and builds the packages.
- `.github/workflows/build.yml`: checks kernel.org daily for a new 7.3.y release.
  Then it builds the packages and publishes them as a GitHub release.

## Packages

Each release has packages for Ubuntu 24.04, Ubuntu 26.04 and Debian 13, on amd64 and arm64:

- `linux-image-<version>-zabbly`
- `linux-headers-<version>-zabbly`

The release also has a `config-<arch>-<distribution>.diff` file for each build.
It shows the changes that `make olddefconfig` made to the configuration.

Install both packages for your distribution and architecture:

```sh
apt install ./linux-image-*.deb ./linux-headers-*.deb
```

The kernel is not signed for Secure Boot.
The build skips the debug symbol package to keep the downloads small.
