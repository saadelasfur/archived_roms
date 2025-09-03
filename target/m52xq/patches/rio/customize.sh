SKIPUNZIP=1

rm -f "$WORK_DIR/kernel/"*.img

LOG "- Replacing kernel binaries"
cp -a "$SRC_DIR/target/m52xq/patches/rio/images/"* "$WORK_DIR/kernel"

LOG_STEP_IN "- Removing kernel modules in vendor"
DELETE_FROM_WORK_DIR "vendor" "lib/modules"
LOG_STEP_OUT
