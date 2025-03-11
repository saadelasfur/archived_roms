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

# NERV configuration file
ROM_VERSION="1.1.0"
ROM_VERSION+="-$(git rev-parse --short HEAD)"

# Source ROM firmware
case "$TARGET_SINGLE_SYSTEM_IMAGE" in
    # Qualcomm
    "qssi_64")
        # Galaxy S25 (One UI 7)
        SOURCE_FIRMWARE="SM-S931B/EUX/350466671872843"
        SOURCE_EXTRA_FIRMWARES=()
        SOURCE_API_LEVEL=35
        SOURCE_PRODUCT_FIRST_API_LEVEL=35
        SOURCE_VNDK_VERSION=35
        SOURCE_HAS_SYSTEM_EXT=true
        # SEC Product Feature
        SOURCE_HAS_MASS_CAMERA_APP=false
        SOURCE_IS_ESIM_SUPPORTED=true
        ;;
    *)
        echo "\"$TARGET_SINGLE_SYSTEM_IMAGE\" is not a valid system image."
        return 1
        ;;
esac

return 0
