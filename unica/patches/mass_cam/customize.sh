if ! $SOURCE_HAS_MASS_CAMERA_APP; then
    if $TARGET_HAS_MASS_CAMERA_APP; then
        ADD_TO_WORK_DIR "r11sxxx" "system" "system/priv-app/SamsungCamera/SamsungCamera.apk" 0 0 644 "u:object_r:system_file:s0"
    else
        LOGW "TARGET_HAS_MASS_CAMERA_APP is not set. Ignoring"
    fi
else
    LOGW "SOURCE_HAS_MASS_CAMERA_APP is set. Ignoring"
fi
