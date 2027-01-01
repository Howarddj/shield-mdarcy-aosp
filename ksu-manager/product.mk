# Copied to vendor/shield-ksu by build.sh, next to your manager APK (manager.bin).
# Not named .apk: the build refuses APKs in PRODUCT_COPY_FILES.
PRODUCT_COPY_FILES += \
    vendor/shield-ksu/manager.bin:$(TARGET_COPY_OUT_PRODUCT)/etc/shield-ksu/manager.bin \
    vendor/shield-ksu/install.sh:$(TARGET_COPY_OUT_PRODUCT)/etc/shield-ksu/install.sh \
    vendor/shield-ksu/shield-ksu.rc:$(TARGET_COPY_OUT_PRODUCT)/etc/init/shield-ksu.rc
