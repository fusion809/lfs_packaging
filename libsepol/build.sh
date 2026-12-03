#!/bin/bash
set -e
name=libsepol
_name=selinux
repo=SELinuxProject/$_name
homepage="https://github.com/$repo"
description="SELinux binary policy manipulation library."
version=$(gh_ver $repo)
depends=(glibc)
filename="$name-$version.tar.gz"
direname="${filename/.tar.*/}"
ghr_download "$repo" "$version" "$filename" || ghr_download "$repo" "v$version" "$filename"
unpk_enter "$filename" "$direname"
maki USE_LFS=y
cd ../
rm -rf "$filename" "$direname"
echo "$version" | sudo tee "/var/lib/custom-packages/$name"
