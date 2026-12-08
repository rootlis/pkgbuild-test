# pkgbuild-test

A testbed for merging ps4-homebrew-dev & ps5-payload-dev package
sources.

## Usage

You can build & install these packages a couple ways, depending on your
operating system.

The big catch: cross-compiled packages have the special architectures
`x86_64_ps4` and `x86_64_ps5`. To install them with `pacman -U` or
`pacman -S`, add the following to your `pacman.conf`:

```
[options]
Architecture = x86_64_ps4 x86_64_ps5
```

If you install using `ci-libs.sh` and don't call `pacman -U` directly,
changing `pacman.conf` is not necessary; the script overrides your
system config at build time.

### Debian full bootstrap (`ci-libs.sh`)

Hard-code the build order in `ci-libs.sh`, then call it with the right
environment variable. All previous versions of these packages will
uninstall before building and installing the defined set to your system.

```
# Build for PS4
CARCH=x86_64_ps4 ./ci-libs.sh

# Build for PS5
CARCH=x86_64_ps5 ./ci-libs.sh
```

Note: `ci-libs.sh` relies on a manual build order and disables
dependency checking at build-time.

### Pacman-based incremental build & release (`pkgctl`)

Using the compatible `devtools` fork is more or less the same as when
working with Arch sources.

```
# Build the PS4 version of openlibm
pkgctl build --arch x86_64_ps4 --repo pacbrew openlibm

# Build all available versions of zlib
pkgctl build --repo pacbrew zlib

# Release zlib
pkgctl release --repo pacbrew zlib
pkgctl db update

# Rebuild zlib, release, and update DB in one step
pkgctl build --rebuild -r -u --repo pacbrew zlib
```

#### Release tagging

`pkgctl release --repo pacbrew` commits the relevant package sources
with the message `upgpkg: pkgbase pkgver`, creates a
signed tag `pkgbase/pkgver`, and uploads build artifacts
to the Pacman binary host.

#### Version bump checking

```
$ pkgctl version check *
Out-of-date
 ! curl: upgrade from version 8.18.0 to 8.23.0
 ! libmicrohttpd: upgrade from version 1.0.1 to 1.0.11
 ! libpsl: upgrade from version 0.21.5 to 0.23.3
 ! openlibm: upgrade from version 0.8.6 to 0.8.8
 ! openssl: upgrade from version 3.5.2 to 4.1.1
 ! ps4-homebrew-sdk-git: upgrade from version 0.8.4.r1.g848af7d to 0.9

Summary
 ✓ Up-to-date: 9
 ! Out-of-date: 6
```

## Merged PKGBUILD organization

To make these PKGBUILDs compatible with existing package tooling, a few
things changed:

- Directory names match each PKGBUILD's unique `pkgbase` or `pkgname`,
  so `dbscripts` can locate a tagged release's source files.

- Packages receive a `pkgbase` with a version number when PS4/PS5
  sources don't match. For example, the PS4 `libcxx` uses LLVM 15
  sources, and the PS5 `libcxx` uses LLVM 18 sources. They have been
  given `pkgbase`s `libcxx15` and `libcxx18`, respectively.

- Packages using a a Git source receive a `-git` suffix.

- `pkgver` on `-git` packages is automatically set to the latest
  version.

Each console architecture has its own config stored at
`.config/makepkg/$CARCH.conf` that prevents the system's
`/etc/makepkg.conf` from leaking into the build. I've also moved some
repeated code out of the PKGBUILDs:

- SDK path discovery previously in `prepare()` functions

- `options()` arrays
