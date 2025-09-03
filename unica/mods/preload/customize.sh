# Samsung Messages
# https://galaxystore.samsung.com/detail/com.samsung.android.messaging
DOWNLOAD_FILE "$(GET_GALAXY_STORE_DOWNLOAD_URL "com.samsung.android.messaging")" \
    "$WORK_DIR/system/system/preload/SMessages/SMessages.apk"

# Samsung Notes
# https://galaxystore.samsung.com/detail/com.samsung.android.app.notes
DOWNLOAD_FILE "$(GET_GALAXY_STORE_DOWNLOAD_URL "com.samsung.android.app.notes")" \
    "$WORK_DIR/system/system/preload/SNotes/SNotes.apk"

# Samsung Calculator
# https://galaxystore.samsung.com/detail/com.sec.android.app.popupcalculator
DOWNLOAD_FILE "$(GET_GALAXY_STORE_DOWNLOAD_URL "com.sec.android.app.popupcalculator")" \
    "$WORK_DIR/system/system/preload/SCalculator/SCalculator.apk"

# Samsung Clock
# https://galaxystore.samsung.com/detail/com.sec.android.app.clockpackage
DOWNLOAD_FILE "$(GET_GALAXY_STORE_DOWNLOAD_URL "com.sec.android.app.clockpackage")" \
    "$WORK_DIR/system/system/preload/SClock/SClock.apk"

# Samsung Calendar
# https://galaxystore.samsung.com/detail/com.samsung.android.calendar
DOWNLOAD_FILE "$(GET_GALAXY_STORE_DOWNLOAD_URL "com.samsung.android.calendar")" \
    "$WORK_DIR/system/system/preload/SCalendar/SCalendar.apk"

# Samsung Voice Recorder
# https://galaxystore.samsung.com/detail/com.sec.android.app.voicenote
DOWNLOAD_FILE "$(GET_GALAXY_STORE_DOWNLOAD_URL "com.sec.android.app.voicenote")" \
    "$WORK_DIR/system/system/preload/SVoiceRecorder/SVoiceRecorder.apk"

sed -i "/system\/preload/d" "$WORK_DIR/configs/fs_config-system" \
    && sed -i "/system\/preload/d" "$WORK_DIR/configs/file_context-system"
while read -r i; do
    FILE="$(echo -n "$i"| sed "s.$WORK_DIR/system/..")"
    [ -d "$i" ] && echo "$FILE 0 0 755 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-system"
    [ -f "$i" ] && echo "$FILE 0 0 644 capabilities=0x0" >> "$WORK_DIR/configs/fs_config-system"
    FILE="$(echo -n "$FILE" | sed 's/\./\\./g')"
    echo "/$FILE u:object_r:system_file:s0" >> "$WORK_DIR/configs/file_context-system"
done <<< "$(find "$WORK_DIR/system/system/preload")"

rm -f "$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"
while read -r i; do
    FILE="$(echo "$i" | sed "s.$WORK_DIR/system..")"
    echo "$FILE" >> "$WORK_DIR/system/system/etc/vpl_apks_count_list.txt"
done <<< "$(find "$WORK_DIR/system/system/preload" -name "*.apk" | sort)"
