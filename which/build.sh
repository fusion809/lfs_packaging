#!/bin/bash
set -e
name=which
description="Utility to show the full path of commands."
homepage="https://gnu.org/s/which/"
version=$(gnu_ver $name)
depends=(glibc)
filename="$name-$version.tar.gz"
direname="${filename/.tar.*/}"
gnu_download "$name" "$filename"
unpk_enter "$filename" "$direname"
cmi --prefix=/usr
cd ..
rm -rf "$filename" "$direname"
echo "$version" | sudo tee "/var/lib/custom-packages/$name"
