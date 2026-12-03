# ResetBLProps (SukiSU / KernelSU fork)

Fork of [Astoritin/ResetBLProps](https://github.com/Astoritin/ResetBLProps), repacked so the
bootloader property reset actually runs on **KernelSU / SukiSU** (and Magisk).

## Why this fork exists

The original v1.1 installs `reset_bl_props.sh` into `/data/adb/service.d/` from `customize.sh`.
That is a Magisk-style installer flow; on KernelSU/SukiSU the directory/script may never be
created, so the module shows as installed but does nothing.

This fork uses a normal module `service.sh` instead, which KernelSU/SukiSU executes natively.

## Changes vs. original v1.1

- Uses module `service.sh` + `system.prop` instead of `/data/adb/service.d` + `customize.sh`.
- `resetprop` lookup: `command -v resetprop`, fallback to `/data/adb/ksu/bin/resetprop`.
- Boot wait is a 120s polling loop instead of blocking forever on `sys.boot_completed`.
- Silent by design: since v1.2.2 it does not write `/sdcard/resetbl_props.log`.
- Keeps the original property list, including Realme-specific props and recovery boot mode handling.
- Module id changed to `resetblprops_sukisu`; uninstall the old `reset_bl_props` module to avoid confusion.

## Install

1. Remove/disable the original `ResetBLProps` module.
2. Install the right zip:
   - KernelSU / SukiSU: `ResetBLProps-SukiSU.zip` (no `META-INF`)
   - Magisk: `ResetBLProps-Magisk.zip` (with `META-INF`)
3. Reboot.
4. Check `getprop ro.boot.verifiedbootstate` (expected `green`).

Expected:

```text
ro.boot.verifiedbootstate=green
ro.boot.vbmeta.device_state=locked
ro.secureboot.lockstate=locked
```

> v1.2.2 removes the `/sdcard/resetbl_props.log` logging. The old log file is only removed by
> `uninstall.sh`; no new log is created.
>
> v1.2.3 adds `system.prop` so props are applied in KernelSU's post-fs-data stage, and splits the
> release into a SukiSU zip (no `META-INF`) and a Magisk zip (with `META-INF`).

## Notes

- This only spoofs system properties. It does not change the real bootloader state or
  hardware-backed Key Attestation; if a checker reads TEE attestation, it can still report orange.
- The module keeps working across reboots through `service.sh`.

## Credits

- [LSPosed Developers / Shamiko](https://github.com/LSPosed) — original bootloader property reset script
- [Astoritin/ResetBLProps](https://github.com/Astoritin/ResetBLProps) — the original repack
- [Zygisk Next](https://github.com/Dr-TSNG/ZygiskNext) — root solution detection ideas
