#!/bin/bash
set -e
name=poppler
description="PDF rendering library based on xpdf 3.0."
homepage="https://poppler.freedesktop.org/"
get_version() {
	local inst_ver=$(pkgver $name)
	local lfs_vers=$(lfs_ver $name)
	local up_ver=$(wget -T 10 -t 2 -qO- "$homepage" | grep -E "poppler-[0-9]+\.[0-9]+\.[0-9]+" -o | cut -d '-' -f 2 | sort -V | tail -n 1)
	ver_check "$up_ver" "$inst_ver" "$lfs_vers" && return
	local mon_ver=$(uver $name)
	ver_check "$mon_ver" "$inst_ver" "$lfs_vers" && return
	local vat_ver=$(vatver $name)
	ver_check "$vat_ver" "$inst_ver" "$lfs_vers" && return

	local arch_ver=$(aver $name)
	ver_check "$arch_ver" "$inst_ver" "$lfs_vers" && return
	fver "$name" "$inst_ver"
}
get_dversion() {
	local up_ver=$(wget -T 10 -t 2 -qO- "$homepage" 2>/dev/null | grep -E "poppler-data-[0-9]+\.[0-9]+\.[0-9]+" -o | cut -d '-' -f 3 | sort -V | tail -n 1)
	local lfs_vers=$(wget -T 5 -t 1 -cqO- https://www.linuxfromscratch.org/blfs/view/git/general/poppler.html | grep "poppler-data-[0-9.]+" -oE | head -n 1 | sed 's/poppler-data-//g' | sed 's/\.$//g')
	local inst_ver=$(pkgver $name 2)
	ver_check "$up_ver" "$inst_ver" "$lfs_vers" && return
	local arch_ver=$(aver poppler-data)
	ver_check "$arch_ver" "$inst_ver" "$lfs_vers" && return
	local art_ver=$(artver poppler-data)
	ver_check "$art_ver" "$inst_ver" "$lfs_vers" && return
	fver "$name" "$inst_ver"
}
version=$(get_version)
depends=(brotli bzip2 cairo curl cyrus-sasl dbus double-conversion elfutils expat fontconfig freetype gcc glib2 glibc gpgme gpgmepp graphite2 harfbuzz icu lcms2 libassuan libdrm libffi libglvnd libgpg-error libidn2 libjpeg-turbo libpciaccess libpng libpsl tiff libunistring libwebp libx11 libxau libxcb libxdmcp libxext libxkbcommon libxml2 libxrender libxshmfence libxxf86vm llvm lm-sensors mesa nghttp2 nspr nss openjpeg openldap openssl pcre2 pixman qt6 spirv-tools systemd texlive tiff util-linux wayland xz zlib zstd)
filename="$name-$version.tar.xz"
dversion=$(get_dversion)
if [[ -z "$dversion" ]]; then
	for f in "$name"-data-*.tar.gz; do
		if [[ -f "$f" ]]; then
			dversion=$(echo "$f" | sed -E 's/.*poppler-data-([0-9.]+)\.tar\.gz/\1/')
			break
		fi
	done
fi
[[ -n "$dversion" ]] || dversion="0.4.12"
data_filename="$name-data-$dversion.tar.gz"
direname="${filename/.tar.*/}"
download_src "https://poppler.freedesktop.org/$filename"
download_src "https://poppler.freedesktop.org/$data_filename"
unpk_enter "$filename" "$direname"
options=(-D CMAKE_BUILD_TYPE=Release   \
      -D CMAKE_INSTALL_PREFIX=/usr  \
      -D TESTDATADIR=$PWD/testfiles \
      -D ENABLE_QT5=OFF             \
      -D ENABLE_UNSTABLE_API_ABI_HEADERS=ON \
      -G Ninja)
cmaki "${options[@]}"
sudo su -c "install -v -m755 -d           /usr/share/doc/$direname &&
cp -vr ../glib/reference/html /usr/share/doc/$direname"
tar -xf ../../$data_filename
cd ${data_filename/.tar.*/}
sudo make prefix=/usr install
cd ../..
rm -rf "$filename" "$direname" "$data_filename"
printf '%s\n%s\n' "$version" "$dversion" | sudo tee "/var/lib/custom-packages/$name"
