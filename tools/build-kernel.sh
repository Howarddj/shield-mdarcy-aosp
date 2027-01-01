#!/usr/bin/env bash
# Builds the Tegra 6.12 kernel in AOSP's Kleaf workspace. Untested.
# Usage: build-kernel.sh <kernel-dir> <android-dir>
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
kdir="$(realpath -m "$1")"; top="$(realpath -e "$2")"
mkdir -p "$kdir" && cd "$kdir"
[ -d .repo ] || repo init -u https://android.googlesource.com/kernel/manifest -b common-android16-6.12 --depth=1
mkdir -p .repo/local_manifests && cp "$here/local_manifests/kernel.xml" .repo/local_manifests/
repo sync -c -j4 --no-tags
ksu="$kdir/vendor/nvidia/kernel/drivers/kernelsu"
# switching from the ksu branch: take KernelSU back out of the kernel source
if [ -d "$ksu" ] && ! compgen -G "$here/patches/kernel/vendor/nvidia/kernel/*KernelSU*.patch" >/dev/null; then
    git -C "$kdir/vendor/nvidia/kernel" checkout -q HEAD -- drivers/Kconfig drivers/Makefile
    rm -rf "$ksu"
    echo "KernelSU: removed from the kernel tree"
fi
"$here/tools/apply-patches.sh" "$kdir" "$here/patches/kernel"
# Trust the KernelSU manager you built yourself (ksu branch only).
if [ -d "$ksu" ]; then
    mk="${KSU_MANAGER_MK:-$HOME/.config/shield-ksu/manager.mk}"
    if [ -f "$mk" ]; then
        cp "$mk" "$ksu/manager.mk"; echo "KernelSU: trusting your manager ($mk)"
    else
        rm -f "$ksu/manager.mk"; echo "KernelSU: no $mk, only the official manager will be trusted"
    fi
fi
tools/bazel run --//vendor/nvidia/tegra:kernel_version=6.12 //vendor/nvidia/tegra:tegra_dist -- --destdir="$kdir/dist"
out="$top/device/nvidia/foster-kernel"
mkdir -p "$out"
cp "$kdir"/dist/Image.gz "$kdir"/dist/*.dtb "$kdir"/dist/*.ko \
    "$kdir"/dist/system_dlkm.modules.load "$out/"
echo "Kernel, DTBs and modules copied to $out"
