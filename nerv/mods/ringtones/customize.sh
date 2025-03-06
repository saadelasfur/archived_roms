if ! grep -q "Morning_Flower" "$WORK_DIR/configs/file_context-system"; then
    {
        echo "/system/media/audio/ringtones/SoundTheme/Galaxy/ACH_Morning_Flower\.ogg u:object_r:system_file:s0"
        echo "/system/media/audio/ringtones/SoundTheme/Galaxy/ACH_Morning_Glory\.ogg u:object_r:system_file:s0"
    } >> "$WORK_DIR/configs/file_context-system"
fi
if ! grep -q "Morning_Flower" "$WORK_DIR/configs/fs_config-system"; then
    {
        echo "system/media/audio/ringtones/SoundTheme/Galaxy/ACH_Morning_Flower.ogg 0 0 644 capabilities=0x0"
        echo "system/media/audio/ringtones/SoundTheme/Galaxy/ACH_Morning_Glory.ogg 0 0 644 capabilities=0x0"
    } >> "$WORK_DIR/configs/fs_config-system"
fi
