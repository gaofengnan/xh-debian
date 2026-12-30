![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/gaofengnan/xh-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/gaofengnan/xh-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/gaofengnan/xh-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/gaofengnan/xh-debian)

<h1>
   <p align="center">
     <a href="https://www.debian.org/"><img src="https://github.com/gaofengnan/xh-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104"></a>
     <br>xh for Debian
   </p>
</h1>
<p align="center">
 A friendly and fast tool for sending HTTP requests.
</p>

# xh for Debian

> Fork of [dariogriffo/xh-debian](https://github.com/dariogriffo/xh-debian) (MIT); the original packaging is by Dario Griffo. Served at [deb.gaofn.xyz](https://deb.gaofn.xyz) for Debian 12 (bookworm) and 13 (trixie).

This repository contains build scripts to produce the _unofficial_ Debian and
Ubuntu packages (.deb) for [xh](https://github.com/ducaale/xh/) hosted at
[deb.gaofn.xyz](https://deb.gaofn.xyz)

**The package is called `xh`**, the same name and the same file layout as the
`xh` package in the official Debian and Ubuntu archives (source `rust-xh`):
`/usr/bin/xh`, the `xhs` symlink (xh with `https://` as the default scheme),
the `xh(1)` man page with an `xhs(1)` link, and bash, zsh and fish completions.
This package carries the latest upstream release, so it replaces the archive's
`xh` on a normal `apt upgrade`.

Currently supported distros are:
- Debian Bookworm (v12), Trixie (v13), Forky (v14), Sid
- Ubuntu Jammy (22.04), Noble (24.04), Questing (25.10), Resolute (26.04), Stonking (26.10)

Supported architectures:
- amd64 (x86_64) - All distributions
- arm64 (aarch64) - All distributions
- armhf (32-bit ARM) - All distributions

Upstream only publishes Linux builds for these three architectures, so there
are no i386, armel, ppc64el, s390x or riscv64 packages.

One package per architecture is built and shared by every suite
(`xh_<version>-<build>~griffo_<arch>.deb`). It ships upstream's own release
binaries unchanged: static musl binaries on amd64 and arm64 (no dependencies),
and a glibc binary on armhf (glibc 2.16 floor, so it runs on every supported
suite).

### Versioning

Debian forky and sid already ship xh 0.26.3 as `0.26.3-4`. A
`0.26.3-1~griffo` would sort below it, so the first release of 0.26.3 here
is build 5 (`0.26.3-5~griffo`, release `0.26.3+5`). New upstream versions start
again at build 1, which sorts above any older archive version.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the xh source code, see
[xh](https://github.com/ducaale/xh/).

## Install/Update

### The Debian way

```sh
sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.gpg -o /etc/apt/keyrings/deb.gaofn.xyz.gpg
sudo curl -fsSL https://deb.gaofn.xyz/deb.gaofn.xyz.sources -o /etc/apt/sources.list.d/deb.gaofn.xyz.sources
# Debian 12 (bookworm): fetch deb.gaofn.xyz-bookworm.sources instead
sudo apt update
sudo apt install -y xh
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/gaofengnan/xh-debian/releases) page.
2. Install it with apt, so the dependencies are pulled in.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <xh_version> <build_version> <architecture>
# Example: ./build.sh 0.26.3 5 arm64
```

### Build for all architectures
```sh
./build.sh <xh_version> <build_version> all
# Example: ./build.sh 0.26.3 5 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64, armhf)

## Disclaimer

- This repo is not open for issues related to xh. This repo is only for _unofficial_ Debian packaging.
