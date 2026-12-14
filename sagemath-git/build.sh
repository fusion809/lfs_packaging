#!/bin/bash
set -e
name=sagemath-git
names=sage-git
_name=sage
repo=sagemath/$_name
homepage="https://www.sagemath.org/"
description="Open-source mathematics software system integrating multiple others."
version=$(gh_com $repo)
depends=(blas-lapack-git brotli bzip2 cmake dav1d freetype gcc glibc glpk gmp icu lcms2 libaom libavif libffi libjpeg-turbo libpng libtirpc libunwind libwebp libxau libxcb libxdmcp libyaml make mpc mpfr ncurses openblas openjpeg pcre2 python qhull r readline suitesparse svt-av1 tiff xz zlib zstd)
direname="$name-$version"
if [[ -n $_name ]]; then
	sudo chown $USER -R  $_name
fi
download_github "$repo"
cd $_name
git checkout $version
sudo rm -rf /opt/$direname
sudo mkdir -p /opt/$direname

if ! [[ -d /home/builder ]]; then
	sudo useradd -m builder
fi

sudo chown -R builder /opt/$direname .
sudo -u builder -H bash -c "
./bootstrap
./configure --prefix=/opt/$direname --with-python=/usr/bin/python3 --with-sage-venv=yes --disable-editable
until make -j$(nproc); do
    sudo systemctl restart ntpd
    export SAGE_KEEP_BUILD_SPKGS=yes
    sed -i.bak '1i#include <ctime>' \
    /opt/$direname/var/tmp/sage/build/brial-1.2.15/src/groebner/src/interpolate.cc
    make -j$(nproc)
done
"
sudo ln -sf /opt/$direname /opt/$names

if ! [[ -f /usr/share/pixmaps/$name.png ]]; then
    sudo wget -c https://pbs.twimg.com/profile_images/464486563427004417/CoAviUnx_400x400.png -O /usr/share/pixmaps/$name.png
fi

if ! [[ -f /usr/share/icons/hicolor/512x512/apps/$name.png ]]; then
    sudo cp /usr/share/pixmaps/sagemath.png /usr/share/icons/hicolor/512x512/apps/$name.png
fi

# Find python version dynamically from venv directory
venv_dir=$(find /opt/$names/var/lib/sage -maxdepth 1 -type d -name "venv-python*" | head -n 1)

# Symlink sage binary into /opt/$direname/bin
sudo ln -sf "$venv_dir/bin/sage" /opt/$direname/bin/sage

# Environment setup
#sudo tee /etc/profile.d/sagemath.sh << EOF
#export SAGE_ROOT=/opt/sage
#export VENV_ROOT=\$(ls \$SAGE_ROOT/var/lib/sage/venv-python* -ld | rev \
#| cut -d ' ' -f 1 | rev)
#pathappend \$SAGE_ROOT/bin:\$VENV_ROOT/bin
#pathappend \$SAGE_ROOT/lib:\$VENV_ROOT/lib LD_LIBRARY_PATH
#EOF
#sudo chmod +x /etc/profile.d/sagemath.sh

sudo tee /usr/bin/$names << EOF
#!/bin/bash
export SAGE_ROOT=/opt/$names
export VENV_ROOT=\$(ls \$SAGE_ROOT/var/lib/sage/venv-python* -ld | rev \
	| cut -d ' ' -f 1 | rev)
export PATH=\$PATH:\$SAGE_ROOT/bin:\$VENV_ROOT/bin
export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:\$SAGE_ROOT/lib:\$VENV_ROOT/lib
\$SAGE_ROOT/bin/sage "\$@"
EOF
sudo chmod +x /usr/bin/$names
sudo tee /usr/share/applications/$names.desktop << EOF
[Desktop Entry]
Name=SageMath (git)
Exec=gnome-terminal -- /usr/bin/$names
Type=Application
Icon=$name
Categories=Development;Education;Math;Science;
EOF

sudo tee /usr/bin/$names-jupyterlab << EOF
#!/bin/bash
export SAGE_ROOT=/opt/$names
export VENV_ROOT=\$(ls \$SAGE_ROOT/var/lib/sage/venv-python* -ld | rev \
	| cut -d ' ' -f 1 | rev)
export PATH=\$PATH:\$SAGE_ROOT/bin:\$VENV_ROOT/bin
export LD_LIBRARY_PATH=\$LD_LIBRARY_PATH:\$SAGE_ROOT/lib:\$VENV_ROOT/lib
\$SAGE_ROOT/bin/sage -n jupyterlab
EOF
sudo chmod +x /usr/bin/$names-jupyterlab

sudo tee /usr/share/applications/$names-jupyterlab.desktop << EOF
[Desktop Entry]
Name=SageMath JupyterLab (git)
Exec=gnome-terminal -- /usr/bin/$names-jupyterlab
Type=Application
Icon=jupyterlab
Categories=Development;Education;Math;Science;
EOF

sudo chown -R root:root /opt/$direname
for element in $(ls -d /opt/sagemath-git-* | grep -v "$version" | sed 's|.*/opt/sagemath-git-||g'); do
    sudo rm -rf "/opt/sagemath-git-$element"
done
echo "$version" | sudo tee "/var/lib/custom-packages/$name"
