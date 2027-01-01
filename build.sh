#!/usr/bin/env bash
# AOSP (android-16.0.0_r4) Android TV for Shield TV Pro 2019. EXPERIMENTAL: never booted.
# This script serves both branches: "ksu" adds ksu-manager/ and the KernelSU patches.
# Usage: ./build.sh [android-dir] [kernel-dir]
# NVIDIA's firmware files are downloaded from NVIDIA and extracted on the first run.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
top="${1:-$HOME/android/aosp-shield}"; kdir="${2:-$HOME/android/aosp-shield-kernel}"
missing=()
for c in repo git git-lfs brotli 7z simg2img tar ar zstd wget identify convert unlz4 \
         llvm-objdump fdtput xxd file python python3; do
    command -v "$c" >/dev/null || missing+=("$c")
done
[ ${#missing[@]} -eq 0 ] || { echo "Missing commands: ${missing[*]}" >&2; exit 1; }
# KernelSU branch: build the TV manager first, so the kernel can trust its key.
conf="${SHIELD_KSU_CONFIG:-$HOME/.config/shield-ksu}"
if [ -d "$here/ksu-manager" ] && { [ ! -f "$conf/manager.apk" ] || [ ! -f "$conf/manager.mk" ]; }; then
    src="${KSU_SRC:-$(dirname "$(realpath -m "$kdir")")/ksu-tv}"
    # full clone: the manager's version number comes from history
    [ -d "$src/.git" ] || git clone -b tv https://github.com/Howarddj/KernelSU.git "$src"
    git -C "$src" checkout -q 66ebde1957abade5e879e0a3935b275fa7cb0631
    SHIELD_KSU_CONFIG="$conf" "$src/build-manager.sh"
fi
mkdir -p "$top" && cd "$top"
# The extract scripts need exactly patchelf 0.18.0; they look for it here first.
pe=prebuilts/extract-tools/linux-x86/bin/patchelf-0_18
if [ ! -x "$pe" ]; then
    tmp="$(mktemp -d)"
    wget -qO "$tmp/patchelf.tar.gz" https://github.com/NixOS/patchelf/releases/download/0.18.0/patchelf-0.18.0-x86_64.tar.gz
    echo "ce84f2447fb7a8679e58bc54a20dc2b01b37b5802e12c57eece772a6f14bf3f0  $tmp/patchelf.tar.gz" | sha256sum -c --quiet
    tar -xzf "$tmp/patchelf.tar.gz" -C "$tmp" ./bin/patchelf
    install -D -m755 "$tmp/bin/patchelf" "$pe"
    rm -rf "$tmp"
fi
[ -d .repo ] || repo init -u https://android.googlesource.com/platform/manifest -b refs/tags/android-16.0.0_r4 --depth=1 --git-lfs
mkdir -p .repo/local_manifests && cp "$here/local_manifests/shield.xml" .repo/local_manifests/
repo sync -c -j4 --no-tags
SKIP=kernel "$here/tools/apply-patches.sh" "$top" "$here/patches"
if [ ! -f vendor/nvidia/.extracted ]; then
    # the extract scripts look for the converter at this path
    install -D -m755 "$here/tools/sdat2img.py" tools/extract-utils/sdat2img.py
    # unpacked firmware is far too big for a RAM-backed /tmp
    mkdir -p tmp
    TMPDIR="$PWD/tmp" ./device/nvidia/foster/extract-files.sh
    touch vendor/nvidia/.extracted
fi
KSU_MANAGER_MK="$conf/manager.mk" "$here/tools/build-kernel.sh" "$kdir" "$top"
rm -rf vendor/shield-ksu
if [ -d "$here/ksu-manager" ]; then
    mkdir -p vendor/shield-ksu
    cp "$here"/ksu-manager/{product.mk,install.sh,shield-ksu.rc} vendor/shield-ksu/
    cp "$conf/manager.apk" vendor/shield-ksu/manager.bin
fi
set +u
source build/envsetup.sh
lunch full_foster-bp4a-userdebug
# a standard build must not inherit the manager from an earlier ksu build
if [ ! -d "$here/ksu-manager" ] && [ -d out/target/product/foster/system/product/etc/shield-ksu ]; then
    m installclean
fi
m
