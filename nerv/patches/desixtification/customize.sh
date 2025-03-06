# [
MOD_PATH="$SRC_DIR/nerv/patches/desixtification"

REMOVE_FROM_WORK_DIR()
{
    local FILE_PATH="$1"

    if [ -e "$FILE_PATH" ]; then
        local FILE
        local PARTITION
        FILE="$(echo -n "$FILE_PATH" | sed "s.$WORK_DIR/..")"
        PARTITION="$(echo -n "$FILE" | cut -d "/" -f 1)"

        echo "Debloating /$FILE"
        rm -rf "$FILE_PATH"

        [[ "$PARTITION" == "system" ]] && FILE="$(echo "$FILE" | sed 's.^system/system/.system/.')"
        FILE="$(echo -n "$FILE" | sed 's/\//\\\//g')"
        sed -i "/$FILE /d" "$WORK_DIR/configs/fs_config-$PARTITION"

        FILE="$(echo -n "$FILE" | sed 's/\./\\\\\./g')"
        sed -i "/$FILE /d" "$WORK_DIR/configs/file_context-$PARTITION"
    fi
}

SET_PROP()
{
    local PROP="$1"
    local VALUE="$2"
    local FILE="$3"

    if [ ! -f "$FILE" ]; then
        echo "File not found: $FILE"
        return 1
    fi

    if [[ "$2" == "-d" ]] || [[ "$2" == "--delete" ]]; then
        PROP="$(echo -n "$PROP" | sed 's/=//g')"
        if grep -Fq "$PROP" "$FILE"; then
            echo "Deleting \"$PROP\" prop in $FILE" | sed "s.$WORK_DIR..g"
            sed -i "/^$PROP/d" "$FILE"
        fi
    else
        if grep -Fq "$PROP" "$FILE"; then
            local LINES

            echo "Replacing \"$PROP\" prop with \"$VALUE\" in $FILE" | sed "s.$WORK_DIR..g"
            LINES="$(sed -n "/^${PROP}\b/=" "$FILE")"
            for l in $LINES; do
                sed -i "$l c${PROP}=${VALUE}" "$FILE"
            done
        else
            echo "Adding \"$PROP\" prop with \"$VALUE\" in $FILE" | sed "s.$WORK_DIR..g"
            echo "$PROP=$VALUE" >> "$FILE"
        fi
    fi
}
# ]

echo "Prepairing..."
echo "system/system_ext/lib 0 0 755 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-system"
echo "/system/system_ext/lib u:object_r:system_lib_file:s0" >> "$WORK_DIR/configs/file_context-system"
mkdir -p "$WORK_DIR/system/system/system_ext/lib"

FTE="linker.tar system_libs.tar system_ext_libs.tar"
for file in $FTE
do
    tar xf "$MOD_PATH/files/$file" -C "$MOD_PATH/files"
done

echo "Copying all libraries"
cp -a --preserve=all "$MOD_PATH/files/system/lib/"* "$WORK_DIR/system/system/lib"
cp -a --preserve=all "$MOD_PATH/files/system/lib64/"* "$WORK_DIR/system/system/lib64"
cp -a --preserve=all "$MOD_PATH/files/system/system_ext/lib/"* "$WORK_DIR/system/system/system_ext/lib"

echo "Patching linker"
cp -a --preserve=all "$MOD_PATH/files/system/bin/linker" "$WORK_DIR/system/system/bin/linker"
cp -a --preserve=all "$MOD_PATH/files/system/bin/linker_asan" "$WORK_DIR/system/system/bin/linker_asan"
cp -a --preserve=all "$MOD_PATH/files/system/bin/bootstrap/linker" "$WORK_DIR/system/system/bin/bootstrap/linker"
cp -a --preserve=all "$MOD_PATH/files/system/bin/bootstrap/linker_asan" "$WORK_DIR/system/system/bin/bootstrap/linker_asan"

REMOVE_FROM_WORK_DIR "$WORK_DIR/system/system/lib/modules"

echo "Setting fs_config/file_context"
cat "$MOD_PATH/configs/fs_config" >> "$WORK_DIR/configs/fs_config-system"
cat "$MOD_PATH/configs/file_context" >> "$WORK_DIR/configs/file_context-system"

echo "Removing 32-Bit flags"
SET_PROP "ro.zygote" "zygote64" "$WORK_DIR/vendor/default.prop"
SET_PROP "dalvik.vm.dex2oat64.enabled" "true" "$WORK_DIR/vendor/build.prop"
SET_PROP "ro.vendor.product.cpu.abilist" "arm64-v8a" "$WORK_DIR/vendor/build.prop"
SET_PROP "ro.vendor.product.cpu.abilist32" "" "$WORK_DIR/vendor/build.prop"
SET_PROP "ro.vendor.product.cpu.abilist64" "arm64-v8a" "$WORK_DIR/vendor/build.prop"

echo "Adjust Dynamic IMEI"
SET_PROP "ril.support.dynamic_imei" "true" "$WORK_DIR/system/system/build.prop"

# Cleanup
rm -f "$MOD_PATH/files.zip" \
    && rm -rf "$MOD_PATH/files" \
    && rm -rf "$MOD_PATH/configs"

echo "Desixtification complete"
