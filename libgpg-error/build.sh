#!/bin/bash
set -e
name=libgpg-error
homepage="https://www.gnupg.org"
description="Support library for libgcrypt."
repo="gpg/$name"
version=$(gh_ver $repo)
filename="$name-$version.tar.gz"
direname="${filename/.tar.gz/}"
depends=(glibc)
#download_src "https://www.gnupg.org/ftp/gcrypt/$name/$filename"
gha_download "$repo" "$direname" $filename
unpk_enter "$filename" "$name-$direname"
cmi --prefix=/usr --sysconfdir=/etc --disable-doc
sudo su -c "install -v -m644 -D README /usr/share/doc/$direname/README"
cd ..
rm -rf $filename $direname
echo $version | sudo tee /var/lib/custom-packages/$name
