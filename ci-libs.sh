#!/usr/bin/env bash

# Unified build script for PS4/PS5 package sources
# See makepkg(8) for exit codes

cd "$(dirname "$(realpath "${BASH_SOURCE[0]}")")"
MAKEPKG_LIBRARY=${MAKEPKG_LIBRARY:-/usr/share/makepkg}
. "$MAKEPKG_LIBRARY/util/message.sh"


PKGS_PS4=(
	ps4-homebrew-sdk-git openlibm zlib libcxx15 openmp15 bzip2 dht
	enet expat faad2 fast_float fmt freetype fontconfig giflib glm
	harfbuzz jansson lame lexbor libb64 libconfig libdeflate
	libfribidi libass libiconv libmad libmicrodns-git
	libmodplug libmpeg2 libnatpmp libnfs libogg flac libpng libpsl
	libsamplerate libsmb2 libsodium libtheora libutp libvorbis
	libyuv lz4 miniupnpc mpg123 dav1d json-c libevent libjpeg-turbo
	libquickjs libvpx libwebp luajit openssl curl libssh libssh2
	opus libsndfile sqlite tinyxml2 xz libxml2 yaml-cpp zstd
	libarchive libzip glslang mesa glu glew vulkan-headers ffmpeg
	SDL2 SDL2_ttf SDL2_net SDL2_mixer SDL2_image SDL2_gfx
	SDL2_kitchensink openal physfs rmlui libplacebo mpv
)

PKGS_PS5=(
	ps5-payload-sdk-git openlibm libcxx18 openmp18 fast_float fmt
	bzip2 zlib xz zstd libarchive libdeflate
	openssl libssh
	libevent libiconv libfribidi libpsl
	libconfig json-c tinyxml2 yaml-cpp libxml2 expat jansson
	miniupnpc
	file libb64 libnatpmp libutp
	sqlite libmicrohttpd libmicrodns-git
	libnfs libsmb2 libssh2
	libpng libjpeg-turbo libwebp giflib
	freetype harfbuzz fontconfig
	libsamplerate libsodium libogg libvorbis flac opus
	mpg123 lame libmad faad2 libmodplug libsndfile
	libass
	libvpx libmpeg2 libtheora libx264
	vulkan-headers mesa enet glm glu glew
	dht
	SDL2 SDL2_mixer SDL2_ttf SDL2_image SDL2_net SDL2_gfx
	lua luajit libquickjs
	imgui rmlui curl ffmpeg SDL2_kitchensink
	openal love
	shsrv # for prospero-shsrv-shell
	websrv # for prospero-websrv-elfldr
)

case $CARCH in
x86_64_ps4)
	devprefix=ps4-homebrew
	export PACMAN="$PWD/pacman-ps4"
	set -- "${PKGS_PS4[@]}"
	;;
x86_64_ps5)
	devprefix=ps5-payload
	export PACMAN="$PWD/pacman-ps5"
	set -- "${PKGS_PS5[@]}"
	;;
*)
	error 'Invalid CARCH %s' $CARCH
	plainerr 'usage: CARCH=(x86_64_ps4|x86_64_ps5) %s' "$0"
	exit 12
esac

for PKG do
	shift
	[ -f $PKG/PKGBUILD ] && set -- $@ $PKG || invalid+=($PKG)
done
[ ${#invalid[@]} -gt 0 ] && {
	error 'Package source not found for:'
	plainerr '%s' ${invalid[@]}
	#exit 12
}

sudo "$PACMAN" -R --noconfirm $devprefix-dev

set -e
for PKG do makepkg \
	--config "$PWD/.config/makepkg/$CARCH.conf" \
	--force \
	--clean \
	--cleanbuild \
	--install \
	--noconfirm \
	--nodeps \
	--dir $PKG
done
