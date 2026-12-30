#!/usr/bin/env bash
# AOSP (android-16.0.0_r4) Android TV for Shield TV Pro 2019. EXPERIMENTAL: never compiled.
# Usage: ./build.sh [android-dir] [kernel-dir]
# NVIDIA's firmware files are downloaded from NVIDIA and extracted on the first run.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
top="${1:-$HOME/android/aosp-shield}"; kdir="${2:-$HOME/android/aosp-shield-kernel}"
missing=()
for c in repo git git-lfs brotli 7z simg2img tar ar zstd wget identify convert unlz4 \
         patchelf llvm-objdump fdtput xxd file python python3; do
    command -v "$c" >/dev/null || missing+=("$c")
done
[ ${#missing[@]} -eq 0 ] || { echo "Missing commands: ${missing[*]}" >&2; exit 1; }
[ "$(patchelf --version)" = "patchelf 0.18.0" ] || { echo "The extract scripts need patchelf 0.18.0" >&2; exit 1; }
mkdir -p "$top" && cd "$top"
[ -d .repo ] || repo init -u https://android.googlesource.com/platform/manifest -b refs/tags/android-16.0.0_r4 --depth=1 --git-lfs
mkdir -p .repo/local_manifests && cp "$here/local_manifests/shield.xml" .repo/local_manifests/
repo sync -c -j4 --no-tags
SKIP=kernel "$here/tools/apply-patches.sh" "$top" "$here/patches"
if [ ! -f vendor/nvidia/.extracted ]; then
    # the extract scripts look for the converter at this path
    install -D -m755 "$here/tools/sdat2img.py" tools/extract-utils/sdat2img.py
    ./device/nvidia/foster/extract-files.sh
    touch vendor/nvidia/.extracted
fi
"$here/tools/build-kernel.sh" "$kdir" "$top"
set +u
source build/envsetup.sh
lunch full_foster-bp4a-userdebug
m
