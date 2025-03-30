SKIPUNZIP=1

# [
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

        FILE="$(echo -n "$FILE" | sed 's/\//\\\//g')"
        sed -i "/$FILE/d" "$WORK_DIR/configs/fs_config-$PARTITION"

        FILE="$(echo -n "$FILE" | sed 's/\./\\\\\./g')"
        sed -i "/$FILE/d" "$WORK_DIR/configs/file_context-$PARTITION"
    fi
}

GET_DECODER_JAR()
{
    local JAR_FILE="$TOOLS_DIR/decoder.jar"
    local DOWNLOAD_URL="https://github.com/fei-ke/OmcTextDecoder/releases/download/v0.4/omc-decoder.jar"

    if [ ! -f "$JAR_FILE" ]; then
        curl -L -s -o "$JAR_FILE" "$DOWNLOAD_URL"
    fi
}

DECODE_XMLS()
{
    local DECODER_JAR="$TOOLS_DIR/decoder.jar"
    local XMLS="$(find "$WORK_DIR/optics" -type f -name "cscfeature.xml")"

    for xml in $XMLS; do
        decoded="$(dirname "$xml")/out_cscfeature.xml"
        java -jar "$DECODER_JAR" -d -i "$xml" &> /dev/null
        rm -f "$xml"
        mv "$decoded" "$xml"
    done
}

MODIFY_XMLS()
{
    while read xml; do
        COUNTRY_ISO="$(sed -n "/<\/FeatureSet>/,\$p" "$xml" | sed "1d;\$d")"
        [[ -n "$COUNTRY_ISO" ]] && sed -i "/<\/FeatureSet>/,\$d" "$xml"

        sed -i "/<\/FeatureSet>/d" "$xml" \
            && sed -i "/<\/SamsungMobileFeature>/d" "$xml"

        if grep -q "TURKEY" "$xml"; then
            TO_DELETE="
            CscFeature_GMS_SetClientIDBaseCr
            CscFeature_GMS_SetClientIDBaseMs
            CscFeature_GMS_SetClientIDBaseVs
            CscFeature_SystemUI_ConfigOpBrandingForIndicatorIcon
            "

            for line in $TO_DELETE; do
                sed -i "/$line/d" "$xml"
            done
        fi

        for line in $VALUES_TO_DELETE; do
            sed -i "/$line/d" "$xml"
        done

        for line in $VALUES_TO_ADD; do
            FEATURE="$(echo -n "$line" | cut -d '=' -f1)"
            VALUE="$(echo -n "$line" | cut -d '=' -f2)"

            sed -i "/$FEATURE/d" "$xml"
            echo "    <$FEATURE>$VALUE</$FEATURE>" >> "$xml"
        done

        sed -n "/<FeatureSet>/,/<\/FeatureSet>/p" "$xml" | sed "1d;\$d" | sort > "$xml.sorted"
        sed -i "/<FeatureSet>/,/<\/FeatureSet>/d" "$xml"
        {
            echo "  <FeatureSet>"
            cat "$xml.sorted"
            echo "  </FeatureSet>"
        } >> "$xml"
        rm -f "$xml.sorted"

        [[ -n "$COUNTRY_ISO" ]] && echo "$COUNTRY_ISO" >> "$xml"

        echo "</SamsungMobileFeature>" >> "$xml"
    done <<< "$(find "$WORK_DIR/optics" -type f -name "cscfeature.xml")"
}

ENCODE_XMLS()
{
    local DECODER_JAR="$TOOLS_DIR/decoder.jar"
    local XMLS="$(find "$WORK_DIR/optics" -type f -name "cscfeature.xml")"

    for xml in $XMLS; do
        encoded="$(dirname "$xml")/out_cscfeature.xml"
        java -jar "$DECODER_JAR" -e -i "$xml" &> /dev/null
        rm -f "$xml"
        mv "$encoded" "$xml"
    done
}
# ]

VALUES_TO_DELETE="
CscFeature_SetupWizard_SupportEsimAsPrimary
"

VALUES_TO_ADD="
CscFeature_Audio_SupportSafeMediaVolumeDialog=TRUE
CscFeature_Calendar_SetColorOfDays=XXXXXBR
CscFeature_Camera_CameraFlicker=50hz
CscFeature_Camera_DefaultQuality=superfine
CscFeature_Camera_ShutterSoundMenu=TRUE
CscFeature_Clock_DisableIsraelCountry=TRUE
CscFeature_Common_SupportZProjectFunctionInGlobal=TRUE
CscFeature_Contact_SupportUiccPrompt=TRUE
CscFeature_LockScreen_ConfigCarrierTextPolicy=DisplayUsimText,DisplayPlmnAtBottom
CscFeature_Message_EnableReplyAll=TRUE
CscFeature_Message_EnableSpeedDial=TRUE
CscFeature_NFC_ConfigAdvancedSettings=enable
CscFeature_NFC_ConfigCardmodeRoutingTypeForHce=ROUTE_ON_WHEN_SCREEN_ON
CscFeature_NFC_ConfigDynamicFirmwareLoading=KOO
CscFeature_NFC_ConfigReaderModeUI=KOREA
CscFeature_NFC_DefStatus=OFF
CscFeature_NFC_StatusBarIconType=DEFAULT
CscFeature_RIL_USIMPersonalizationKOR=TRUE
CscFeature_Setting_DisableIsraelCountry=TRUE
CscFeature_Setting_EnableHwVersionDisplay=TRUE
CscFeature_Setting_SupportMenuSmartTutor=FALSE
CscFeature_Setting_SupportRealTimeNetworkSpeed=TRUE
CscFeature_SystemUI_ConfigMaxRssiLevel=5
CscFeature_SystemUI_ConfigOverrideDataIcon=LTE
CscFeature_VoiceCall_ConfigOpStyleForVolte=KOR_OPEN_VOLTE,KOR_VOLTE
CscFeature_VoiceCall_ConfigRecording=RecordingAllowed
CscFeature_Wifi_SupportAdvancedMenu=TRUE
"

REMOVE_FROM_WORK_DIR "$WORK_DIR/optics/configs/carriers/single/ILO"
REMOVE_FROM_WORK_DIR "$WORK_DIR/optics/configs/carriers/single/ILP"
REMOVE_FROM_WORK_DIR "$WORK_DIR/prism/etc/carriers/single/ILO"
REMOVE_FROM_WORK_DIR "$WORK_DIR/prism/etc/carriers/single/ILP"

GET_DECODER_JAR
DECODE_XMLS
MODIFY_XMLS
