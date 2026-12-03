#!/system/bin/sh
MODDIR=${0%/*}
LOG=/sdcard/resetbl_props.log

# Wait for boot (max 120s) instead of blocking forever.
i=0
while [ "$(getprop sys.boot_completed)" != "1" ] && [ "$i" -lt 120 ]; do
  sleep 1
  i=$((i+1))
done

# KernelSU provides resetprop at /data/adb/ksu/bin; Magisk has it in PATH.
RP="$(command -v resetprop 2>/dev/null)"
[ -z "$RP" ] && RP="/data/adb/ksu/bin/resetprop"
[ -x "$RP" ] || RP="resetprop"

{
  echo "date=$(date)"
  echo "resetprop=$RP"
  echo "before.verifiedbootstate=$(getprop ro.boot.verifiedbootstate)"
  echo "before.flash_locked=$(getprop ro.boot.flash.locked)"
  echo "before.vbmeta_device_state=$(getprop ro.boot.vbmeta.device_state)"
  echo "before.secureboot_lockstate=$(getprop ro.secureboot.lockstate)"
} > "$LOG" 2>&1

check_reset_prop() {
  NAME="$1"
  EXPECTED="$2"
  VALUE="$($RP "$NAME" 2>/dev/null)"
  [ -z "$VALUE" ] || [ "$VALUE" = "$EXPECTED" ] || $RP -n "$NAME" "$EXPECTED" >> "$LOG" 2>&1
}

contains_reset_prop() {
  NAME="$1"
  CONTAINS="$2"
  NEWVAL="$3"
  VALUE="$($RP "$NAME" 2>/dev/null)"
  case "$VALUE" in
    *"$CONTAINS"*) $RP -n "$NAME" "$NEWVAL" >> "$LOG" 2>&1 ;;
  esac
}

# Xiaomi / general bootloader props
check_reset_prop "ro.boot.vbmeta.device_state" "locked"
check_reset_prop "ro.boot.verifiedbootstate" "green"
check_reset_prop "ro.boot.flash.locked" "1"
check_reset_prop "ro.boot.veritymode" "enforcing"
check_reset_prop "ro.boot.warranty_bit" "0"
check_reset_prop "ro.warranty_bit" "0"
check_reset_prop "ro.build.type" "user"
check_reset_prop "ro.build.tags" "release-keys"
check_reset_prop "ro.vendor.boot.warranty_bit" "0"
check_reset_prop "ro.vendor.warranty_bit" "0"
check_reset_prop "vendor.boot.vbmeta.device_state" "locked"
check_reset_prop "vendor.boot.verifiedbootstate" "green"
check_reset_prop "sys.oem_unlock_allowed" "0"
check_reset_prop "ro.secureboot.lockstate" "locked"

# Realme specific (kept from the original script)
check_reset_prop "ro.boot.realmebootstate" "green"
check_reset_prop "ro.boot.realme.lockstate" "1"

# Hide recovery boot mode (Magisk recovery boot)
contains_reset_prop "ro.bootmode" "recovery" "unknown"
contains_reset_prop "ro.boot.bootmode" "recovery" "unknown"
contains_reset_prop "vendor.boot.bootmode" "recovery" "unknown"

{
  echo "after.verifiedbootstate=$(getprop ro.boot.verifiedbootstate)"
  echo "after.flash_locked=$(getprop ro.boot.flash.locked)"
  echo "after.vbmeta_device_state=$(getprop ro.boot.vbmeta.device_state)"
  echo "after.secureboot_lockstate=$(getprop ro.secureboot.lockstate)"
} >> "$LOG" 2>&1

chmod 0644 "$LOG" 2>/dev/null
