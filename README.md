![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/dariogriffo/hl-debian/total)
![GitHub Downloads (all assets, latest release)](https://img.shields.io/github/downloads/dariogriffo/hl-debian/latest/total)
![GitHub Release](https://img.shields.io/github/v/release/dariogriffo/hl-debian)
![GitHub Release Date](https://img.shields.io/github/release-date/dariogriffo/hl-debian)

<h1>
   <p align="center">
     <a href="https://github.com/pamburus/hl"><img src="https://github.com/dariogriffo/hl-debian/blob/main/hl-logo.svg" alt="hl Logo" width="128" style="margin-right: 20px"></a>
     <a href="https://www.debian.org/"><img src="https://github.com/dariogriffo/hl-debian/blob/main/debian-logo.png" alt="Debian Logo" width="104" style="margin-left: 20px"></a>
     <br>hl for Debian
   </p>
</h1>
<p align="center">
 A fast log viewer and processor that turns JSON and logfmt logs into clear, human-readable output.
</p>

# hl for Debian

This repository contains build scripts to produce the _unofficial_ Debian packages
(.deb) for [hl](https://github.com/pamburus/hl/) hosted at [deb.griffo.io](https://deb.griffo.io)

The package and the command are both called `hl`.

Currently supported Debian distros are:
- Bookworm (v12)
- Trixie (v13)
- Forky (v14)
- Sid (testing)

Currently supported Ubuntu distros are:
- Jammy (22.04)
- Noble (24.04)
- Questing (25.10)
- Resolute (26.04)
- Stonking (26.10)

Supported architectures:
- amd64 (x86_64)
- arm64 (aarch64)

Upstream only publishes Linux binaries for these two architectures, so there
are no i386, armhf, armel or riscv64 packages.

The packages include upstream's prebuilt `hl` binary (the glibc build, which
needs glibc 2.18 or newer and so runs on every supported release), the man
page and shell completions for bash, fish and zsh. hl prints the man page and
completions itself; they are generated at build time from the binary.
`less` is recommended: hl pipes its output through it when stdout is a
terminal.

This is an unofficial community project to provide a package that's easy to
install on Debian. If you're looking for the hl source code, see
[hl](https://github.com/pamburus/hl/).

## Install/Update

📖 **Step-by-step install guide:** [Debian](https://deb.griffo.io/install-latest-hl-in-debian.html) · [Ubuntu](https://deb.griffo.io/install-latest-hl-in-ubuntu.html)

### The Debian way

> ⚠️ **apt access requires a yearly subscription**
> ([deb.griffo.io](https://deb.griffo.io)). To use this tool for free, download
> the .deb from the [Releases](https://github.com/dariogriffo/hl-debian/releases) page
> and install it manually (see below).

```sh
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://deb.griffo.io/EA0F721D231FDD3A0A17B9AC7808B4DD62C41256.asc | sudo gpg --dearmor --yes -o /etc/apt/keyrings/deb.griffo.io.gpg
echo "deb [signed-by=/etc/apt/keyrings/deb.griffo.io.gpg] https://deb.griffo.io/apt $(lsb_release -sc 2>/dev/null) main" | sudo tee /etc/apt/sources.list.d/deb.griffo.io.list
sudo apt update
sudo apt install -y hl
```

### Manual Installation

1. Download the .deb package for your architecture from
   the [Releases](https://github.com/dariogriffo/hl-debian/releases) page.
2. Install the downloaded .deb package.

```sh
sudo apt install ./<filename>.deb
```
## Updating

To update to a new version, just follow any of the installation methods above. There's no need to uninstall the old version; it will be updated correctly.

## Building

### Build for single architecture
```sh
./build.sh <hl_version> <build_version> <architecture>
# Example: ./build.sh 0.36.8 1 arm64
```

### Build for all architectures
```sh
./build.sh <hl_version> <build_version> all
# Example: ./build.sh 0.36.8 1 all
```

## Roadmap

- [x] Produce a .deb package on GitHub Releases
- [x] Set up a debian mirror for easier updates
- [x] Multi-architecture support (amd64, arm64)

## Disclaimer

- This repo is not open for issues related to hl. This repo is only for _unofficial_ Debian packaging.
