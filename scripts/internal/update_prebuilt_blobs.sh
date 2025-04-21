#!/usr/bin/env bash
#
# Copyright (C) 2023 Salvo Giangreco
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#

# shellcheck disable=SC2001

set -Ee

# [
GET_LATEST_FIRMWARE()
{
    curl -s --retry 5 --retry-delay 5 "https://fota-cloud-dn.ospserver.net/firmware/$REGION/$MODEL/version.xml" \
        | grep latest | sed 's/^[^>]*>//' | sed 's/<.*//'
}
#]

if [ "$#" != 1 ]; then
    echo "Usage: update_prebuilt_blobs <path>"
    exit 1
fi

case "$1" in
    "nerv/patches/mass_cam")
        MODULE="$1"
        FW="SM-A566E/INS/356300330313812"
        BLOBS="$(find "$SRC_DIR/nerv/patches/mass_cam/system" -type f | sed "s.$SRC_DIR/nerv/patches/mass_cam.system.")"
        ;;
    "nerv/patches/product_feature/fingerprint/optical_fod")
        MODULE="$1"
        FW="SM-X716B/EUX/353439961234567"
        BLOBS="$(find "$SRC_DIR/nerv/patches/product_feature/fingerprint/optical_fod/system" -type f \
            -not -path "*/priv-app/*" | sed "s.$SRC_DIR/nerv/patches/product_feature/fingerprint/optical_fod.system.")"
        ;;
    "nerv/patches/product_feature/fingerprint/side_fp")
        MODULE="$1"
        FW="SM-F741B/EUX/358899541234566"
        BLOBS="$(find "$SRC_DIR/nerv/patches/product_feature/fingerprint/side_fp/system" -type f \
            | sed "s.$SRC_DIR/nerv/patches/product_feature/fingerprint/side_fp.system.")"
        ;;
    "nerv/patches/vndk/30")
        MODULE="$1"
        FW="SM-A736B/XME/352828291234563"
        BLOBS="system/system/system_ext/apex/com.android.vndk.v30.apex"
        ;;
    *)
        echo "Unsupported path: $1"
        exit 1
        ;;
esac

MODEL=$(echo -n "$FW" | cut -d "/" -f 1)
REGION=$(echo -n "$FW" | cut -d "/" -f 2)

[ -z "$(GET_LATEST_FIRMWARE)" ] && exit 1
if [[ "$(GET_LATEST_FIRMWARE)" == "$(cat "$SRC_DIR/$MODULE/.current")" ]]; then
    echo "Nothing to do."
    exit 0
fi

echo -e "Updating $MODULE blobs\n"

export SOURCE_FIRMWARE="$FW"
export TARGET_FIRMWARE="$FW"
export SOURCE_EXTRA_FIRMWARES=""
export TARGET_EXTRA_FIRMWARES=""
bash "$SRC_DIR/scripts/download_fw.sh"
bash "$SRC_DIR/scripts/extract_fw.sh"

for i in $BLOBS; do
    if [[ "$i" == *"system_ext/apex/com.android.vndk.v"* ]]; then
        rm -rf "$SRC_DIR/nerv/patches/vndk/30/com.android.vndk.v30.apex."*
        split -db 52428800 "$FW_DIR/${MODEL}_${REGION}/$i" \
            "$SRC_DIR/nerv/patches/vndk/30/com.android.vndk.v30.apex."

        continue
    fi

    if [[ "$i" == "system/system/system_ext/"* ]]; then
        cp -a --preserve=all "$FW_DIR/${MODEL}_${REGION}/$i" \
            "$SRC_DIR/$MODULE/$(echo "$i" | sed "s.system/system/system_ext/.system_ext/.")" || true
    elif [[ "$i" == "system/system/"* ]]; then
        cp -a --preserve=all "$FW_DIR/${MODEL}_${REGION}/$i" \
            "$SRC_DIR/$MODULE/$(echo "$i" | sed "s.system/system/.system/.")" || true
    elif [[ "$i" == "product/"* ]] || [[ "$i" == "vendor/"* ]] || [[ "$i" == "system_ext/"* ]]; then
        cp -a --preserve=all "$FW_DIR/${MODEL}_${REGION}/$i" \
            "$SRC_DIR/$MODULE/$i" || true
    fi
done

cp --preserve=all "$FW_DIR/${MODEL}_${REGION}/.extracted" "$SRC_DIR/$MODULE/.current"

exit 0
