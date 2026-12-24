#!/bin/bash

function ghl_ver {
	local URL="https://github.com/$1.git"
	if [[ "$1" == "avahi/avahi" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		| grep "tags/v[0-9.]+[-rc]*[0-9]*" -E | sed 's|.*tags/v||g' \
		| sort -V | tail -n 1
	elif [[ "$1" == "tauri-apps/tauri" ]]; then
		timeout 5 git ls-remote --tags --refs https://github.com/tauri-apps/tauri.git | grep -v "alpha\|beta\|rc" | grep "tauri-v[0-9.]+" -oE | sed 's/tauri-v//g' | sort -V | tail -n 1
	elif [[ "$1" == "KDE/kcalendarcore" || "$1" == "KDE/kgamma" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
                | grep -v "rc\|alpha\|beta" | grep "tags/v$(pkgver kwindowsystem | cut -d '.' -f1)[0-9.]+" -oE | grep -oE "[0-9.]+" | sort -V | tail -n 1	
	elif [[ "$1" == "KDE/kseexpr" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		| grep -v "rc" \
		| grep -oE "refs/tags/[v]*[0-9]+\.[0-9]+\.[0-8][0-9]*\.[0-9]" \
		| cut -d '/' -f 3 | sed 's/^v//g' | sort -V | tail -n 1 
	elif [[ "$1" == "openpmix/prrte" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" | grep "^3" | sort -V | tail -n 1
	elif [[ "$1" == "openpmix/openpmix" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" | grep "^5" | sort -V | tail -n 1
	elif [[ "$1" == "GNOME/librsvg" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" \
		| grep -oE "[0-9]+.[0-9]+.[0-8][0-9]*" | sort -V | tail -n 1
	elif [[ "$1" == "GNOME/glibmm" && "$2" == "glibmm24" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -oE "2.66.[0-9]+" | sort -V | tail -n 1
	elif [[ "$1" == "postgres/postgres" ]]; then
		timeout 5 git ls-remote --tags --refs $URL \
			| grep -vi "alpha\|beta\|rc" | grep -oE "REL_[0-9]+_[0-9]+" \
			| sed 's/REL_//g' | tr '_' '.' | sort -V | tail -n 1
	elif [[ "$1" == "GNOME/pangomm" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -oE "2.46.[0-9]+" | sort -V | tail -n 1
	elif [[ "$1" == "GNOME/atkmm" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -oE "2.28.[0-9]+" | sort -V | tail -n 1
	elif [[ "$1" == "libsigcplusplus/libsigcplusplus" && "$2" == "libsigcpp2" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" | 
		grep -v "alpha\|beta\|rc" | sed 's|.*tags/||g' -E | grep -oE "^2\.[0-9][02468]\.[0-9]+" | grep -v "\.$"
		sort -V | tail -n 1
	elif [[ "$1" == "KhronosGroup/Vulkan-Loader" ]] \
	|| [[ "$1" == "KhronosGroup/Vulkan-Headers" ]]; then
        timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" \
		| grep -oE "[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+" | sort -V | tail -n 1
	elif [[ "$1" == "GNOME/gcr3" ]]; then
		local URL="https://github.com/GNOME/gcr.git"
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" | grep -oE "3\.[0-8][0-9]*\.[0-9]+" \
		| sort -V | tail -n 1
	elif [[ "$1" == "GNOME/libgtop" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" | grep -oE "2\.[0-8][0-9]*\.[0-9]+" \
		| sort -V | tail -n 1
	elif [[ "$1" == "GNOME/gvfs" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" \
		| grep -oE "[0-9]+\.[0-9][02468]\.[0-8][0-9]*" | sort -V | tail -n 1
	elif [[ "$1" == "GNOME/at-spi2-core" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		| grep -oE "refs/tags/[0-9]+\.[0-9]*[02468]+\.[0-8][0-9]*" \
		| cut -d '/' -f 3 | sort -V | tail -n 1
	elif [[ "$1" == "KDE/kdav" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
			| grep -v "alpha\|beta\|rc" | sed 's|.*tags/v||g' \
			| grep -v "^[12][0-9]" | sort -V | tail -n 1
	elif echo $1 | grep "KDE" &> /dev/null; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		| grep -v "rc\|26\.11\.80" \
		| grep -oE "refs/tags/[v]*[0-9]+\.[0-9]+\.[0-8][0-9]*" \
		| cut -d '/' -f 3 | sed 's/^v//g' | sort -V | tail -n 1 
	elif [[ "$1" == "GNOME/libgweather" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" | 
		grep -v rc | sed 's|.*tags/||g' -E | grep -oE "[0-9.]+" |
		grep "[0-9]\." | grep -v "\.$" | grep -v "^40.0$" |
		sort -V | tail -n 1
	elif [[ "$1" == "GNOME/vala" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" | 
		grep -v "alpha\|beta\|rc" | sed 's|.*tags/||g' -E | grep -oE "[0-9]+\.[0-9][02468]\.[0-9]+" | grep -v "\.$" | grep -v "^40.0$" |
		sort -V | tail -n 1
	elif [[ "$1" == "GNOME/gtkmm" && "$2" == "gtkmm3" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" | 
		grep -v "alpha\|beta\|rc" | sed 's|.*tags/||g' -E | grep -oE "^3\.[0-9][02468]\.[0-9]+" | grep -v "\.$" | grep -v "^40.0$" |
		sort -V | tail -n 1
	elif echo $1 | grep hyfetch &> /dev/null; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		| grep -oE "refs/tags/[0-9]+\.[0-9]+\.[0-8][0-9]*" | cut -d '/' -f 3 \
		| sed 's/^v//g' | sort -V | tail -n 1 
	elif [[ "$1" == "tcltk/tcl" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		| grep "core-[0-9-]+$" -oE | sed 's/^core-//g' | tr '-' '.' | sort -V \
		| tail -n 1
	elif [[ "$1" == "GNOME/gtksourceview" && "$2" == "gtksourceview4" ]]; then
		timeout 5 git ls-remote --tags --refs $URL \
			| grep "refs/tags/4\.[0-9]*[02468]\.[0-9]+" -oE \
			| cut -d '/' -f 3 | sort -V | tail -n 1
	elif [[ "$1" == "golang/go" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		grep -v "rc\|alpha\|beta" | grep "tags/go[0-9.]+" -oE | sed 's/.*go//g' | sort -V | tail -n 1
	elif [[ "$1" == "flatpak/flatpak" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
		| grep "tags/[0-9]+\.[0-9]*[02468]\.[0-9]+" -oE | sed 's|tags/||g' | sort -V | tail -n 1
	elif [[ "$2" == "libopenssl3" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^3(\.[0-9]+)+$" | tr '-' '.' | sort -V | tail -n 1
	elif [[ "$1" == "thunderbird/thunderbird-desktop" ]]; then
		timeout 5 git ls-remote --tags --refs "$URL" \
			| grep -v "[0-9]b[0-9]" | grep "THUNDERBIRD_[0-9_]+" -oE \
			| sed 's/THUNDERBIRD_//g' | tr '_' '.' | sed 's/.$//g' \
			| sort -V | tail -n 1
	else
		timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
		| cut -d '/' -f 3 | grep -viE "alpha|beta|rc|dev|snapshot|init" \
		| sed -E 's/^[a-zA-Z0-9-]*-//g; s/^[vVrR][-_]?//g' | tr '_' '.' \
		| grep -E "^[0-9]+(\.[0-9]+)+$" | tr '-' '.' | sort -V | tail -n 1
	fi
}

function ght_ver {
	if [[ "$1" == "avahi/avahi" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags \
		| grep -E "tags/v[0-9.]+[-rc]*[0-9]*.tar.gz" | sed 's|.*tags/v||g' \
		| sed 's/.tar.gz.*//g' | sort -V | tail -n 1
		return
	elif [[ "$1" == "sagemath/sage" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/sagemath/sage/tags | grep -v "alpha\|beta\|rc" | grep "/tag/[0-9.]+" -oE | cut -d '/' -f 3
		return
	elif [[ "$1" == "nodejs/node" ]]; then
		wget -cqO- -T 5 -t 1 https://github.com/$1/tags | grep "tags/v[0-9.]+" -E | grep ".tar.gz" | sed 's|.*/nodejs/node/archive/refs/tags/v||g' | grep -v "alpha\|beta\|rc" | sed 's|.tar.gz.*||g' | sort -V | tail -n 1
		return
	elif [[ "$1" == "OpenChemistry/molecules" || "$1" == "OpenChemistry/crystals" || "$1" == "gavinhoward/bc" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags \
		| grep -oE "tags/[0-9]+\.[0-9]+\.[0-9]+" | sed 's|.*tags/||g' \
		| sed 's/.tar.gz.*//g' | sort -V | tail -n 1
		return
	elif [[ "$1" == "KDE/kseexpr" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags \
		| grep -E "tags/v[0-9.]+[-rc]*[0-9]*.tar.gz" | sed 's|.*tags/v||g' \
		| sed 's/.tar.gz.*//g' | sort -V | tail -n 1
		return
	elif [[ "$1" == "postgres/postgres" ]]; then
		wget -cqO- -T 5 -t 1 https://github.com/$1/tags \
			| grep "REL_" | grep -vi "alpha\|beta\|rc" | grep -oE "REL_[0-9]+_[0-9]+" \
			| sed 's/REL_//g' | tr '_' '.' | sort -V | tail -n 1
		return
	elif [[ "$1" == "GNOME/gtksourceview" && "$2" == "gtksourceview4" ]]; then
		wget -cqO- -T 5 -t 1 https://download.gnome.org/sources/gtksourceview/4.8/ \
			| grep "4\.8\.[0-9]+" -oE | uniq | sort -V | tail -n 1
		return
	elif [[ "$1" == "julialang/julia" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags/ | grep "tag/v[0-9a-z.-]+" -oE | grep -v "alpha\|rc\|beta" | sed 's|tag/v||g' | sort -V | tail -n 1
		return
	elif [[ "$1" == "golang/go" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/golang/go/tags | grep -v "alpha\|beta\|rc" | grep "tag/go[0-9.]+" -oE | sed 's/.*go//g' | sort -V | tail -n 1
		return
	elif [[ "$1" == "open-mpi/hwloc" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/open-mpi/hwloc/tags | grep -vE "rc[0-9.]+|branch" | grep "hwloc-[0-9.]+" -oE | grep -v "\.$" | cut -d '-' -f 2 | uniq | sort -V | tail -n 1
		return
	elif [[ "$2" == "libopenssl3" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags | grep "tag/openssl-3\.[0-9.]+" -oE | cut -d '-' -f 2 | sort -V | tail -n 1
		return
	elif [[ "$1" == "GNOME/gtkmm" && "$2" == "gtkmm3" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags | grep "tag/3\.[0-9]*[02468]+\.[0-9]+" -oE | cut -d '/' -f 2 | sort -V | tail -n 1
		return
	elif [[ "$1" == "GNOME/glibmm" && "$2" == "glibmm24" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags | grep "tag/2\.66\.[0-9]+" -oE | cut -d '/' -f 2 | sort -V | tail -n 1
		return
	elif [[ "$1" == "GNOME/pangomm" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags | grep "tag/2\.46\.[0-9]+" -oE | cut -d '/' -f 2 | sort -V | tail -n 1
		return
	elif [[ "$1" == "GNOME/atkmm" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags | grep "tag/2\.28\.[0-9]+" -oE | cut -d '/' -f 2 | sort -V | tail -n 1
		return
	elif [[ "$1" == "libsigcplusplus/libsigcplusplus" && "$2" == "libsigcpp2" ]]; then
		wget -T 5 -t 1 -cqO- https://github.com/$1/tags | grep "tag/2\.[0-9]*[02468]+\.[0-9]+" -oE | cut -d '/' -f 2 | sort -V | tail -n 1
		return
	fi
	if [[ "$1" == "GNOME/gcr3" ]]; then
		local repo="GNOME/gcr"
	else
		local repo="$1"
	fi
    local latest_url
    local latest_tag
    local version

    local latest_url=""
    local latest_tag=""
    # Only query /releases/latest if repo uses GitHub releases
    if [[ "$1" != "GNOME/at-spi2-core" && "$1" != "GNOME/gvfs" && "$1" != "GNOME/gcr3" && "$repo" != "GNOME/librsvg" && "$repo" != *"KDE"* && "$repo" != "KhronosGroup/Vulkan-Loader" && "$repo" != "KhronosGroup/Vulkan-Headers" ]]; then
        latest_url=$(curl --max-time 6 --connect-timeout 3 -Ls \
            -o /dev/null -w '%{url_effective}' \
            "https://github.com/$repo/releases/latest")
        latest_tag=$(grep -oP '/tag/\K.*' <<< "$latest_url")
    fi

    # Only use the GitHub "latest release" result if its tag is stable.
    if [[ -n "$latest_tag" ]] && \
	! grep -qiE '(alpha|beta|rc|pre|preview|dev|snapshot|init|[0-9]+\.[0-9]+\.9[0-9])' <<< "$latest_tag"; then

        version=$(sed -nE \
            "s/^${repo#*/}[[:space:]_-]*//i;
             s/^[^0-9]*([0-9]+([._-][0-9]+)*).*/\1/p" \
            <<< "$latest_tag" |
            tr '_' '.' | tr '-' '.' |
            head -n 1)

        if [[ -n "$version" ]]; then
            echo "$version"
            return 0
        fi
    fi

	local URL="https://github.com/$repo/tags.atom"
    # Special handling for libvpx.
    if [[ "$repo" == "webmproject/libvpx" ]]; then
        wget -T 5 -t 1 -cqO- "$URL" | grep -oE 'link.*v[0-9.]+' \
		| sed 's/.*v//' | head -n 1
        return
    elif [[ "$repo" == "GNOME/librsvg" || "$repo" == "GNOME/gjs" ]]; then
		wget -T 5 -t 1 -cqO- "$URL" | grep -v "beta" \
		| grep -oE "[0-9]+\.[0-9]+\.[0-8]" | sort -V | tail -n 1
		return
	elif [[ "$1" == "GNOME/gcr3" ]]; then
		wget -T 5 -t 1 -cqO- "$URL" | grep -v "beta" \
		| grep -oE "3\.[0-8][0-9]*\.[0-9]" | sort -V | tail -n 1
		return
	elif [[ "$1" == "GNOME/gvfs" ]]; then
		wget -T 5 -t 1 -cqO- "$URL" | grep -v "beta" \
		| grep -oE "[0-9]+\.[0-9][02468]\.[0-9]+" | sort -V | tail -n 1
		return
    elif [[ "$repo" == "KhronosGroup/Vulkan-Loader" ]] || \
	[[ "$repo" == "KhronosGroup/Vulkan-Headers" ]]; then
		wget -T 5 -t 1 -cqO- "$URL" | grep -v "beta" \
        | grep -oE "[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+" | sort -V | tail -n 1
		return
    elif [[ "$repo" == "GNOME/at-spi2-core" ]]; then
	    wget -T 5 -t 1 -cqO- "$URL" \
		| grep -oE "[0-9]+\.[0-9]*[02468]+\.[0-8][0-9]*" | sort -V | tail -n 1
		return
    elif echo $repo | grep "KDE" &> /dev/null; then
	    wget -T 5 -t 1 -cqO- "$URL" | grep -v "rc" \
		| grep -v "26\.11\.80" \
		| grep -oE "[0-9]+\.[0-9]+\.[0-8][0-9]*" \
		| sort -V | tail -n 1
	    return
    fi

    # Fall back to finding the highest stable tag.
    wget --timeout=5 -t 1 -cqO- \
        "$URL" |
        grep '<title>' |
        grep -vE '<title>Tags from |(alpha|beta|rc|pre|preview|dev|snapshot|init)' |
        sed -nE \
            "s/.*<title>//;
             s/^${repo#*/}[[:space:]_-]*//i;
             s/^[^0-9]*([0-9]+([._-][0-9]+)*).*/\1/p" |
        tr '_' '.' | tr '-' '.' |
        sort -V |
        tail -n 1
}

function gkap_ver {
	local URL="https://github.com/KDE/$1.git"
	timeout 5 git ls-remote --tags --refs "$URL" \
	| grep -oE "[0-9]+\.[02468]+\.[0-9]+" | sort -V | tail -n 1
}

function goct_ver {
	local URL="https://github.com/gnu-octave/octave.git"
    timeout 5 git ls-remote --tags --refs "$URL" 2>/dev/null \
	| grep "release-" | cut -d '/' -f 3 | sed 's/release-//g' \
	| sed 's/-/./g' | sort -V | tail -n1
}
