# pkgbuild-test

A testbed for merging ps4-homebrew-dev & ps5-payload-dev package
sources.

## Usage

Setup depends on your use case:

### Binary repo (repos.rootless.net)

Cross-compiled packages have the special architectures `x86_64_ps4` and
`x86_64_ps5`. To install them with `pacman -S`, add the following to
your `pacman.conf`:

```
[options]
Architecture = x86_64_ps4 x86_64_ps5

[notpacbrew-ps4]
Server = https://repos.rootless.net/notpacbrew/os/x86_64_ps4

[notpacbrew-ps5]
Server = https://repos.rootless.net/notpacbrew/os/x86_64_ps5
```

Also, locally sign PGP key `F408A7624D0903FA` to verify packages.

```
pacman-key --recv-keys F408A7624D0903FA
pacman-key --lsign-key F408A7624D0903FA
```

### Full bootstrap (`ci-libs.sh`)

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

### Per-PKGBUILD build & release (`pkgctl`)

Using the [compatible `devtools`
fork](https://github.com/rootlis/devtools) is more or less the same as
when working with Arch sources, except you must specify the target repo.
Follow the installation instructions in that repo and add PGP key
`F408A7624D0903FA` to `pacman-key` as above.

```
# Build the PS4 version of openlibm
pkgctl build --arch x86_64_ps4 --repo notpacbrew openlibm

# Build all available versions of zlib
pkgctl build --repo notpacbrew zlib

# Release zlib
pkgctl release --repo notpacbrew zlib
pkgctl db update

# Edit zlib PKGBUILD, rebuild, release, and update DB in one step
pkgctl build -e --rebuild -r -u --repo notpacbrew zlib
```

Note: `devtools` has also been tested on Ubuntu LTS 26.04 in WSL2.

#### Release tagging

`pkgctl release --repo notpacbrew` generates a .SRCINFO, commits the
package sources with the message `upgpkg: pkgbase pkgver`, creates a
signed tag `pkgbase/pkgver`, and uploads build artifacts to the Pacman
binary host.

#### Version bump checking

`.nvchecker.toml` files are included for some sources. Auto-generate new
ones with `pkgctl version setup <pkgbase>` or grab a 0BSD-licensed one
from [other
PKGBUILDs](https://gitlab.archlinux.org/archlinux/packaging/packages).
Check for updates like this:

```
$ pkgctl version check *
Out-of-date
 ! curl: upgrade from version 8.18.0 to 8.24.0
 ! libmicrohttpd: upgrade from version 1.0.1 to 1.0.11
 ! libpsl: upgrade from version 0.21.5 to 0.23.3
 ! openlibm: upgrade from version 0.8.6 to 0.8.8
 ! openssl: upgrade from version 3.5.2 to 4.1.1

Summary
 ✓ Up-to-date: 10
 ! Out-of-date: 5
```

## Merged PKGBUILD organization

To make these PKGBUILDs compatible with existing package tooling, a few
things changed:

- Directory names match each PKGBUILD's unique `pkgbase` or `pkgname`,
  so `dbscripts` can locate a tagged release's source files.

- Packages receive a `pkgbase` with a version number when PS4/PS5
  sources don't match. For example, the PS4 `libcxx` uses LLVM 20
  sources, and the PS5 `libcxx` uses LLVM 18 sources. They have been
  given `pkgbase`s `libcxx20` and `libcxx18`, respectively.

- Packages using a Git source receive a `-git` suffix.

- `pkgver` on `-git` packages is automatically set to the latest
  version.

Each console architecture has its own config stored at
`.config/makepkg/$CARCH.conf` that prevents the system's
`/etc/makepkg.conf` from leaking into the build. I've also moved some
repeated code out of the PKGBUILDs:

- SDK path discovery previously in `prepare()` functions

- `options()` arrays
