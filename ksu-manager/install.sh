#!/system/bin/sh
# KernelSU only accepts a manager installed under /data/app, so a system app would not work.
# Installs the ROM's copy when it is missing or the ROM carries a different one.
apk="${1:-/product/etc/shield-ksu/manager.bin}"
mark="${2:-/data/local/tmp/shield-ksu.sha256}"
sum="$(sha256sum "$apk" | cut -d' ' -f1)"
pm path me.weishu.kernelsu >/dev/null 2>&1 && [ "$(cat "$mark" 2>/dev/null)" = "$sum" ] && exit 0
if cat "$apk" | pm install -r -S "$(stat -c %s "$apk")"; then
    echo "$sum" > "$mark"
else
    log -t shield-ksu "manager install failed"
fi
