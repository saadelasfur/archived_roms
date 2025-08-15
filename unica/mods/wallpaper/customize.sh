SKIPUNZIP=1

rm -f "$WORK_DIR/system/system/priv-app/wallpaper-res/wallpaper-res.apk"

cat "$SRC_DIR/unica/mods/wallpaper/system/priv-app/wallpaper-res/wallpaper-res.apk.00" \
    "$SRC_DIR/unica/mods/wallpaper/system/priv-app/wallpaper-res/wallpaper-res.apk.01" \
    "$SRC_DIR/unica/mods/wallpaper/system/priv-app/wallpaper-res/wallpaper-res.apk.02" \
    > "$WORK_DIR/system/system/priv-app/wallpaper-res/wallpaper-res.apk"
