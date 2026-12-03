#!/bin/bash
set -e
name=libselinux
repo=SELinuxProject/selinux
homepage="https://github.com/$repo"
description="SELinux library and simple utilities."
version=$(gh_ver $repo $name)
depends=(gcc glibc libsepol pcre2)
filename="$name-$version.tar.gz"
direname="${filename/.tar.*/}"
ghr_download "$repo" "$version" "$filename" || ghr_download "$repo" "v$version" "$filename"
unpk_enter "$filename" "$direname"
maki USE_LFS=y
cd ../
rm -rf "$filename" "$direname"
echo "$version" | sudo tee "/var/lib/custom-packages/$name"
