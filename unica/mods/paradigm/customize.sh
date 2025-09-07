LOG_STEP_IN "- Adding Now Brief"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/priv-app/SamsungSmartSuggestions/SamsungSmartSuggestions.apk"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/priv-app/Moments/Moments.apk"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/etc/permissions/privapp-permissions-com.samsung.android.app.moments.xml"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/etc/default-permissions/default-permissions-com.samsung.android.app.moments.xml"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/etc/sysconfig/moments.xml"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/etc/permissions/privapp-permissions-com.samsung.android.smartsuggestions.xml"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/etc/default-permissions/default-permissions-com.samsung.android.smartsuggestions.xml"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/etc/sysconfig/samsungsmartsuggestions.xml"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_COMMON_CONFIG_AI_VERSION" "20251"
SET_FLOATING_FEATURE_CONFIG "SEC_FLOATING_FEATURE_FRAMEWORK_SUPPORT_PERSONALIZED_DATA_CORE" "TRUE"
LOG_STEP_OUT

LOG_STEP_IN "- Adding S25 ringtones"
DELETE_FROM_WORK_DIR "system" "system/media"
ADD_TO_WORK_DIR "pa1qxxx" "system" "system/media"
SET_PROP "vendor" "ro.config.ringtone" "ACH_Galaxy_Bells.ogg"
SET_PROP "vendor" "ro.config.notification_sound" "ACH_Brightline.ogg"
SET_PROP "vendor" "ro.config.alarm_alert" "ACH_Morning_Xylophone.ogg"
SET_PROP "vendor" "ro.config.media_sound" "Media_preview_Touch_the_light.ogg"
SET_PROP "vendor" "ro.config.ringtone_2" "ACH_Atomic_Bell.ogg"
SET_PROP "vendor" "ro.config.notification_sound_2" "ACH_Three_Star.ogg" 
LOG_STEP_OUT

LOG_STEP_IN "- Processing \"Custom boot animation\" by @salvogiangri"
"$SRC_DIR/unica/mods/bootanim/customize.sh"
LOG_STEP_OUT
