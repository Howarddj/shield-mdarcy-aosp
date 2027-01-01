# KernelSU (this `ksu` branch)

KernelSU v3.3.2 is built into the kernel, and the TV manager from
https://github.com/Howarddj/KernelSU (branch `tv`, pinned in `build.sh`) is carried in the ROM.
**Nothing here has run on a Shield.**

## Build
    sudo pacman -S --needed base-devel clang git curl unzip openssl rustup jdk21-openjdk
    git switch ksu && ./build.sh <android-dir> <kernel-dir>

If `~/.config/shield-ksu/manager.apk` and `manager.mk` exist (for example from the Lineage
build) they are reused. Otherwise `build.sh` builds the manager first, which asks you to accept
Google's SDK licences once. Back up `~/.config/shield-ksu/`: it holds your signing key.
Delete `manager.apk` to have it rebuilt after the pinned manager changes.

The kernel only accepts a manager under `/data/app`, so it is not a system app: an init job runs
`pm install` after boot, and again if it is uninstalled or the ROM carries a different copy.
Open it, check KernelSU is reported working, then reboot once.

## Safe mode (disables all modules)
- **Automatic:** after 3 boots in a row that never finish, the next runs in safe mode. It works
  once the manager has been opened.
- **USB keyboard:** press volume-down 3 or more times while booting.
- **adb:** `adb shell setprop persist.sys.safemode 1`, reboot; set it to 0 to leave.
- **Recovery:** with adb in recovery and /data readable,
  `adb shell touch /data/adb/modules/<id>/disable`.

A module that hangs the boot before post-fs-data is not caught by the automatic guard.
