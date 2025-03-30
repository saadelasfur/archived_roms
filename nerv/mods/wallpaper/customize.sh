SKIPUNZIP=1

APK_PATH="$APKTOOL_DIR/system/priv-app/wallpaper-res/wallpaper-res.apk"
INFO_JSON="$APK_PATH/res/raw/resources_info.json"

echo "Modify wallpaper-res.apk"
if [ ! -d "$APK_PATH" ]; then
    bash "$SRC_DIR/scripts/apktool.sh" d "system/priv-app/wallpaper-res/wallpaper-res.apk"
fi

rm -f "$APK_PATH/res/raw/"*.mp4

jq "
    del(.phone[] | select(.type == 10)) |
    del(.types) |
    .phone |= (
        map(select(. != null)) |
        sort_by(.index) |
        to_entries |
        map(
            .value + { 
                index: .key
            }
        )
    )
" "$INFO_JSON" > "$INFO_JSON.temp"

rm -f "$INFO_JSON"
mv -f "$INFO_JSON.temp" "$INFO_JSON"
