SKIPUNZIP=1

# [
APPLY_PATCH()
{
    local PATCH
    local OUT

    cd "$WORK_DIR/system/system/system_ext/etc/selinux"
    PATCH="$SRC_DIR/target/m52xq/patches/selinux/$1"
    OUT="$(patch -p1 -s -t -N --dry-run < "$PATCH")" \
        || echo "$OUT" | grep -q "Skipping patch" || false
    patch -p1 -s -t -N --no-backup-if-mismatch < "$PATCH" &> /dev/null || true
    cd - &> /dev/null
}
# ]

APPLY_PATCH "sepolicy/0001-Patch-sepolicy.patch"

sed -i "/audiomirroring/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
sed -i "/hal_dsms_default/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
sed -i "/hal_dsms_service/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
sed -i "/uwb_regulation_skip_prop/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
sed -i "/ker_app/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
sed -i "/kpp_app/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
sed -i "/kpp_data_file/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
sed -i "/attiqi/d" "$WORK_DIR/system/system/system_ext/etc/selinux/mapping/30.0.cil"
