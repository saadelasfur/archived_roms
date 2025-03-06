SKIPUNZIP=1

if [[ "$SOURCE_VNDK_VERSION" != "$TARGET_VNDK_VERSION" ]]; then
    if $TARGET_HAS_SYSTEM_EXT; then
        SYS_EXT_DIR="$WORK_DIR/system_ext"
        PARTITION="system_ext"
    else
        SYS_EXT_DIR="$WORK_DIR/system/system/system_ext"
        PARTITION="system"
    fi

    mkdir -p "$SYS_EXT_DIR/apex"

    cat "$SRC_DIR/nerv/patches/vndk/30/com.android.vndk.v30.apex.00" \
        "$SRC_DIR/nerv/patches/vndk/30/com.android.vndk.v30.apex.01" \
        "$SRC_DIR/nerv/patches/vndk/30/com.android.vndk.v30.apex.02" > "$SYS_EXT_DIR/apex/com.android.vndk.v30.apex"

        echo "system/system_ext/apex 0 0 755 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-system"
        echo "/system/system_ext/apex u:object_r:system_file:s0" >> "$WORK_DIR/configs/file_context-system"
        echo "system/system_ext/apex/com.android.vndk.v30.apex 0 0 644 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-system"
        echo "/system/system_ext/apex/com\\.android\\.vndk\\.v30\\.apex u:object_r:system_file:s0" >> "$WORK_DIR/configs/file_context-system"

        sed -i "/<\/manifest>/d" "$SYS_EXT_DIR/etc/vintf/manifest.xml"
        {
            echo "    <vendor-ndk>"
            echo "        <version>30</version>"
            echo "    </vendor-ndk>"
            echo "    <vendor-ndk>"
            echo "        <version>31</version>"
            echo "    </vendor-ndk>"
            echo "    <vendor-ndk>"
            echo "        <version>32</version>"
            echo "    </vendor-ndk>"
            echo "    <vendor-ndk>"
            echo "        <version>33</version>"
            echo "    </vendor-ndk>"
            echo "    <vendor-ndk>"
            echo "        <version>34</version>"
            echo "    </vendor-ndk>"
            echo "</manifest>"
        } >> "$SYS_EXT_DIR/etc/vintf/manifest.xml"
else
    echo "SOURCE_VNDK_VERSION and TARGET_VNDK_VERSION are the same. Ignoring"
fi
