#!/usr/bin/env bash

echo "[!] Build prep"
# https://stackoverflow.com/a/44333806
if ! dpkg -l tzdata > /dev/null; then
	sudo ln -fs /usr/share/zoneinfo/America/New_York /etc/localtime
	sudo DEBIAN_FRONTEND=noninteractive apt install -y tzdata
	sudo dpkg-reconfigure --frontend noninteractive tzdata
fi

ARCH="$1"

sudo apt update || true
# this is very silly, but cctools-port
# treats the llvm-build ld as GNU
# and attempts to pass '-z', which
# apple's ld64 doesn't support
# so need GNU ld + clang for that
# also use for (lib)tapi build
sudo apt install -y build-essential \
	autoconf \
	automake \
	cmake \
	coreutils \
	clang \
	git \
	libssl-dev \
	libtool \
	make \
	ninja-build \
	pkg-config \
	python3 || exit 1

# newer apple llvm builds also appear to require
# clang for various compilation flags
# sudo update-alternatives --install /usr/bin/cc cc /usr/bin/clang 100
# sudo update-alternatives --install /usr/bin/c++ c++ /usr/bin/clang++ 100

if [[ $ARCH != "host" ]]; then
sudo apt install -y gcc-$ARCH-linux-gnu g++-$ARCH-linux-gnu || exit 1

# NOTE: change arch listed in section below depending on your target
# Unfortunately, dpkg arch is not always 1:1 with the standard name (e.g., aarch64 -> arm64)
DPKG_ARCH="arm64"
sudo dpkg --add-architecture $DPKG_ARCH

CODENAME="$(. /etc/os-release; echo ${VERSION_CODENAME/*, /})"

# need these as default --add-architecture links 404 :/
if [[ -z "$(cat /etc/apt/sources.list | grep $DPKG_ARCH)" ]]; then
sudo tee -a /etc/apt/sources.list << EOF
deb [arch=$DPKG_ARCH] http://ports.ubuntu.com/ubuntu-ports $CODENAME main restricted
deb [arch=$DPKG_ARCH] http://ports.ubuntu.com/ubuntu-ports $CODENAME-updates main restricted
deb [arch=$DPKG_ARCH] http://ports.ubuntu.com/ubuntu-ports $CODENAME universe
deb [arch=$DPKG_ARCH] http://ports.ubuntu.com/ubuntu-ports $CODENAME-updates universe
deb [arch=$DPKG_ARCH] http://ports.ubuntu.com/ubuntu-ports $CODENAME multiverse
deb [arch=$DPKG_ARCH] http://ports.ubuntu.com/ubuntu-ports $CODENAME-updates multiverse
deb [arch=$DPKG_ARCH] http://ports.ubuntu.com/ubuntu-ports $CODENAME-backports main restricted universe multiverse
EOF
fi

sudo apt update || true
sudo apt install -y libssl-dev:$DPKG_ARCH #libstdc++6:$DPKG_ARCH
fi
