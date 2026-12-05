#!/bin/awk -f

# Do most of the PS4/PS5 PKGBUILD merging busywork
# Usage: semimerge.awk ../abs/{ps5-payload,ps4-homebrew}/PKGBUILD

BEGIN {
	FS = OFS = "="
}

arch=="x86_64_ps4" && ( \
	$1=="pkgver"  || $1=="pkgrel" || $1=="url" || $1=="arch" || \
	$1=="license" || $1=="pkgdesc" \
) { next }

$1=="pkgname" {
	havepkgname=1
	pkgname=$2
	sub(/ps[45]-[^-]*-/, "", $2)
	pkgbase=$2
	prefix=substr(pkgname, 0, length(pkgname)-length(pkgbase))
	if (prefix == "ps5-payload-") {
		arch = "x86_64_ps5"
		printf("pkgbase=%s\n", pkgbase)
		print "pkgname=(ps4-homebrew-$pkgbase ps5-payload-$pkgbase)"
	}
	if (prefix == "ps4-homebrew-") {
		arch = "x86_64_ps4"
	}
	next
}

$1=="url" {
	haveurl=1
	url=$2
	gsub(/["']/, "", url)
	gsub(pkgbase, "$pkgbase")
	print
	next
}

$1=="arch" && arch=="x86_64_ps5" {
	print "arch=(x86_64_ps4 x86_64_ps5)"
	next
}

$1=="options" { next }

$1=="makedepends" && /ps[45]-[^-]*-/ {
	sub(/makedepends/, "makedepends_" arch)
}
$1=="makedepends+" {
	sub(/makedepends\+/, "makedepends")
}

/^groups=\([^)]*\)$/ {
	groups=$0
	next
}

/^prepare()/     { prepare=1 }
/^package()/     { package=1 }
/^build()/       {   build=1 }
prepare && /^}$/ { prepare=0 }
package && /^}$/ { package=0 }
build   && /^}$/ {   build=0 }


prepare && ( \
	/if \[ -z "\$\{PS5_PAYLOAD_SDK\}" \]; then/ || \
	/if \[ -z "\$\{PS4_HOMEBREW_SDK\}" \]; then/\
) { deleteme=1; }

prepare && deleteme && /fi$/ { deleteme=0 }
prepare && deleteme { next }

/^build()/ && arch=="x86_64_ps5" {
	print
	print "\tcase $CARCH in"
	print "\tx86_64_ps4) source \"${PS4_HOMEBREW_SDK}/toolchain/orbis.sh\" ;;"
	print "\tx86_64_ps5) source \"${PS5_PAYLOAD_SDK}/toolchain/prospero.sh\" ;;"
	print "\tesac"
	print ""
	next
}
build && ( /source "\$\{PS/ ) {
	next
}
package && arch=="x86_64_ps5" && /export DESTDIR=/ {
	destdir=$0
	sub(/^[ \t]*export DESTDIR="\$\{/, "", destdir)
	sub(/\}"$/, "", destdir)
	next
}
package && arch=="x86_64_ps5" && destdir {
	gsub(/\$DESTDIR/, "${DESTDIR}")
	gsub(/\$\{DESTDIR\}/, "${" destdir "}")
	gsub(/\$\{DESTDIR\}/, "${PS5_SYSROOT}")
}

/^package()/ {
	sub(/package/, "package_" pkgname)
	print
	printf("\tarch=(%s)\n", arch)
	printf("\t%s\n\n", groups)
	next
}

haveurl     { sub(url, "$url") }
havepkgname { gsub(pkgbase, "$pkgbase") }

{ gsub(/    /, "\t") }

!deleteme
