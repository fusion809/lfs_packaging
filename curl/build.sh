#!/bin/bash
set -e
name=curl
description="Command line tool and library for transferring data with URLs."
repo=$name/$name
homepage="https://curl.se/"
get_version() {
	local inst_ver=$(pkgver $name)
	local lfs_vers=$(lfs_ver $name)
	local up_ver=$(wget -T 5 -t 1 -cqO- https://curl.se/download | grep "curl-[0-9.]+.tar.xz" -oE | sed 's/.tar.xz//g' | cut -d '-' -f 2 | sort -V | tail -n 1)
	ver_check "$up_ver" "$inst_ver" "$lfs_vers" && return
	echo $(gh_ver $repo)
}
version=$(get_version)
filename="$name-$version.tar.xz"
direname="${filename/.tar.*/}"
depends=(brotli cyrus-sasl glibc libidn2 libpsl libpsl libunistring libunistring make-ca nghttp2 nghttp2 openldap openssl zlib zstd)
ghr_download "$repo" "$name-$(echo $version | sed 's/\./_/g')" "$filename"
unpk_enter "$filename" "$direname"
cmi --prefix=/usr --disable-static --with-openssl --with-ca-path=/etc/ssl/certs
sudo su -c "rm -rf docs/examples/.deps &&

find docs \( -name Makefile\* -o  \
             -name \*.1       -o  \
             -name \*.3       -o  \
             -name CMakeLists.txt \) -delete &&

cp -v -R docs -T /usr/share/doc/$direname"
cd ..
rm -rf $filename $direname
echo $version | sudo tee /var/lib/custom-packages/$name
