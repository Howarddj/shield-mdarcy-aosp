# shield-mdarcy-aosp

Android TV for the Shield TV Pro 2019 (mdarcy) on plain AOSP android-16.0.0_r4, without
LineageOS's platform (vendor/lineage, hardware/lineage, or its patched AOSP projects).

**Status: the kernel builds (31 Dec 2026). The Android build completes (1 Jan 2027); nothing has been flashed or booted.**

## TV targets on Android 16 (checked in the android-16.0.0_r4 source)
- `device/google/atv` has `aosp_tv_arm64`, `aosp_tv_x86`, `gsi_tv_arm`, `gsi_tv_arm64` and two SDK targets.
- `products/atv_base.mk`, which the Shield product inherits, is present.
- The device/google and build/make includes in those products resolve. Not built.

## What replaces what
| Was in Lineage | Here |
|---|---|
| lineage_foster product | upstream `full_foster` (inherits `atv_base`) |
| custom boot image hook, XZ ramdisk | `patches/build/make` |
| init hook for model detection | SKU match in `/vendor/bin/init_tegra`; system-side product names are not overridden |
| perfmgr-lineage power HAL | AOSP default power HAL (no tuning) |
| Mesa `Android.mk` allowed | `patches/build/soong` |
| inline kernel build | `tools/build-kernel.sh` (AOSP Kleaf workspace) |

## Still from LineageOS's GitHub
The Tegra device trees, kernel, Mesa and HALs in `local_manifests/` are fetched from there,
pinned. They are the porting source; they are not the Lineage platform.

## Open
- NVIDIA vendor files: `build.sh` runs the Tegra trees' own extract scripts, with
  `tools/sdat2img.py` in place of Lineage's extract-utils. The full download and extraction
  has not been run.
- Some blobs may need Lineage compat libraries (for example `libprotobuf-cpp-lite-3.9.1-vendorcompat`).
- Other AOSP projects that Lineage patches may also be needed. Only a build will show this.
- SELinux, `hardware/*` HALs and Mesa have not been built against AOSP.
- Shield apps and overlays in shield-common are untested.
- Hardware video codec, HDR and upscaler work is not carried over yet.

## Branches
| Branch | What it builds |
|---|---|
| `main` | standard, unrooted |
| `ksu` | KernelSU built into the kernel, with the TV manager app in the ROM (see `KERNELSU.md` there) |

Both use the same source folders: `git switch ksu` (or `main`), then run `./build.sh` again.
Output goes to the same `out/` folder, so copy the images elsewhere before switching.
Shared changes go on `main` and are merged into `ksu`.
