#!/bin/sh
set -eu

# Put aarch64 cross wrappers first on PATH; keep /usr/bin/x86_64-linux-gnu-gcc as HOSTCC.
export PATH="/opt/cross/xbin:${PATH}"

# Debian multiarch arm64 packages install under /usr/include and /usr/lib/aarch64-linux-gnu,
# so PKG_CONFIG_SYSROOT_DIR must remain unset while PKG_CONFIG_LIBDIR targets arm64 .pc files.
export PKG_CONFIG_LIBDIR="/usr/lib/aarch64-linux-gnu/pkgconfig:/usr/share/pkgconfig"
unset PKG_CONFIG_PATH PKG_CONFIG_SYSROOT_DIR

export CC="aarch64-linux-gnu-gcc"
export CXX="aarch64-linux-gnu-g++"
export AR="aarch64-linux-gnu-ar"
export RANLIB="aarch64-linux-gnu-ranlib"
export STRIP="aarch64-linux-gnu-strip"

# OpenBLAS cross-compilation environment (Makefile CLI flags still take precedence if set)
export HOSTCC="/usr/bin/x86_64-linux-gnu-gcc"
export CROSS=1
export CROSS_SUFFIX="aarch64-linux-gnu-"
export TARGET="${TARGET:-ARMV8}"
export BINARY=64

# Preflight: confirm arm64 pkg-config resolution before compiling
pkg-config --cflags --libs freetype2 fontconfig alsa libdrm libsystemd >/dev/null

make -j8 CXX=aarch64-linux-gnu-g++ CC=aarch64-linux-gnu-gcc
make stems
make notes
make iphone

file build/melodee
readelf -h build/melodee
readelf -h build/melodee | grep -Eq 'Machine:[[:space:]]+AArch64'
