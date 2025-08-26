SKIPUNZIP=1

rm -f "$WORK_DIR/kernel/"*.img

if $TARGET_HAS_ROOTED_KERNEL; then
    LOG "- Replacing kernel binaries with Rio (Rooted)"
    cp -a "$SRC_DIR/prebuilts/kernels/rio/m52xq/$TARGET_ROOTED_KERNEL/"* "$WORK_DIR/kernel"
else
    LOG "- Replacing kernel binaries with Rio (Vanilla)"
    cp -a "$SRC_DIR/prebuilts/kernels/rio/m52xq/vanilla/"* "$WORK_DIR/kernel"
fi

LOG_STEP_IN "- Removing kernel modules in vendor"
DELETE_FROM_WORK_DIR "vendor" "lib/modules"
LOG_STEP_OUT
