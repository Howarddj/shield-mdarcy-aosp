#!/usr/bin/env bash
# AOSP (android-16.0.0_r4) Android TV for Shield TV Pro 2019. EXPERIMENTAL: never compiled.
# Usage: ./build.sh [android-dir] [kernel-dir]
#   VENDOR_FROM=DIR  copy NVIDIA's extracted files (vendor/nvidia) from a tree that already has them
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
top="${1:-$HOME/android/aosp-shield}"; kdir="${2:-$HOME/android/aosp-shield-kernel}"
mkdir -p "$top" && cd "$top"
[ -d .repo ] || repo init -u https://android.googlesource.com/platform/manifest -b refs/tags/android-16.0.0_r4 --depth=1 --git-lfs
mkdir -p .repo/local_manifests && cp "$here/local_manifests/shield.xml" .repo/local_manifests/
repo sync -c -j4 --no-tags
SKIP=kernel "$here/tools/apply-patches.sh" "$top" "$here/patches"
if [ -n "${VENDOR_FROM:-}" ]; then
    mkdir -p vendor && cp -a "$VENDOR_FROM/vendor/nvidia" vendor/
fi
[ -d vendor/nvidia ] || { echo "vendor/nvidia missing: set VENDOR_FROM (see README)" >&2; exit 1; }
"$here/tools/build-kernel.sh" "$kdir" "$top"
set +u
source build/envsetup.sh
lunch full_foster-bp4a-userdebug
m
