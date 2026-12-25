# KernelSU sources this after extracting the module files.
ui_print "- Checking extracted StockCAM experimental payload..."
ui_print "- Test APK uses a StockCAM test signature, not the Transsion signature"

CAMERA_DIR="$MODPATH/system_ext/app/TranssionCamera"
APK="$CAMERA_DIR/TranssionCamera.apk"
LIB_DIR="$CAMERA_DIR/lib/arm64"

[ -s "$APK" ] || abort "! TranssionCamera.apk is missing or empty"
APK_BYTES=$(wc -c < "$APK" | tr -d '[:space:]')
[ "$APK_BYTES" = "421108773" ] || abort "! APK size check failed (expected 421108773 bytes, found $APK_BYTES)"

[ -d "$LIB_DIR" ] || abort "! Bundled ARM64 library directory is missing"
LIB_COUNT=0
for LIB in "$LIB_DIR"/*.so; do
    [ -f "$LIB" ] || continue
    [ -s "$LIB" ] || abort "! Empty native library: ${LIB##*/}"
    LIB_COUNT=$((LIB_COUNT + 1))
done

[ "$LIB_COUNT" -eq 42 ] || abort "! Expected 42 non-empty ARM64 libraries, found $LIB_COUNT"

ui_print "- APK verified ($APK_BYTES bytes)"
ui_print "- Verified $LIB_COUNT non-empty ARM64 libraries"
ui_print "- Module payload checks passed"
ui_print "- Toolbar offset reapplied after Transsion top-bar refresh"
ui_print "- Display-responsive controls and 4:3 preview retained"
ui_print "- Beauty is reported smooth; cold/warm performance checks remain exploratory"
ui_print "- Reference module payload was not included"
ui_print "- Camera compatibility still requires on-device testing"
