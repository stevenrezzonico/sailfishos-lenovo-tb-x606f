# Sailfish OS for the Lenovo Tab M10 (TB-X606F)

Community Sailfish OS 5.1 port, dual-booting next to the
[Ubuntu Touch port](https://github.com/stevenrezzonico/ubuntu-touch-lenovo-tb-x606f).
It runs on the same Halium 9 Android system image, kernel and vendor partition
as Ubuntu Touch ("Sailfish on Halium", like Volla's Halium ports), with the
hybris middleware rebuilt for Android 9. Phase 0 findings: [PHASE0.md](PHASE0.md).

**Status (2026-11-29):** boots on the tablet to the Sailfish lockscreen.
Two first-boot fixes were needed: display device nodes for group `video`
(`71-tbx606f-sailfish.rules`) and a hwcomposer-plugin patch for the Halium 9
HWC2 compat layer (`packages/qt5-qpa-hwcomposer-plugin/prepare.sh`). Not yet
checked: touch, Wi-Fi, audio, sensors; Bluetooth services fail at boot.
Debug access on the dev install: `tools/sf.sh` (root SSH over USB, 192.168.2.15).

## Layout on the tablet

| What | Where |
|---|---|
| Ubuntu Touch boot image | `boot` partition (unchanged) |
| Sailfish boot image (`sfos-boot.img`) | `recovery` partition |
| Sailfish root filesystem | `/userdata/sailfish/rootfs.img` (contains the Halium 9 image) |
| Sailfish's Android `/data` | `/userdata/sailfish/android-data` |

Start Sailfish from Ubuntu Touch with
`sudo systemctl reboot --reboot-argument=recovery`; a normal reboot returns to
Ubuntu Touch. The boot image includes the tablet's own SCP firmware (from its
`scp1` partition, kept outside git), so images with it are for local use only.

## Build (WSL Debian, user `pmos`)

```
scripts/phase0-sdk.sh            # Platform SDK + aarch64 target (once)
scripts/target-add-repos.sh      # hw:common repo + device-config build deps (once)
scripts/fetch-sources.sh         # upstream sources, pinned in sources.lock
scripts/prepare-halium-rootfs.sh # Halium 9 system image from the UT port's inputs
scripts/build-all.sh             # android-headers libhybris qt5-qpa-hwcomposer-plugin
                                 # pulseaudio-modules-droid-jb2q droid-config-halium halium-android-rootfs
scripts/target-use-hybris.sh     # swap the target's mesa EGL for our libhybris (once, after libhybris)
scripts/build-all.sh droid-config-halium-tbx606f
scripts/build-boot.sh            # kernel (UT build + kernel/sfos.fragment) + recovery-slot boot image
scripts/build-image.sh           # mic rootfs image -> out/*.rootfs.tar.gz, out/sfos-boot.img
scripts/check-image.sh           # sanity checks on the image
```

## Install (Git Bash, tablet running Ubuntu Touch, USB connected)

```
scripts/install-dualboot.sh out/<name>.rootfs.tar.gz out/sfos-boot.img
```

It backs up the current `recovery` to the UT project's `backup-pre-install/`
first. Undo: `fastboot flash recovery <backup>` and `sudo rm -r /userdata/sailfish`
from Ubuntu Touch.

## Packages built here (Halium 9 / Android 9)

| Package | Source | Change |
|---|---|---|
| android-headers 9.0 | Halium/android-headers `halium-9.0` | spec; provides `droid-hal-devel` |
| libhybris | mer-hybris/libhybris | built against the Android 9 headers |
| qt5-qpa-hwcomposer-plugin | mer-hybris | rebuilt |
| pulseaudio-modules-droid-jb2q | mer-hybris | rebuilt (Android <= 10 audio HAL) |
| droid-config-halium | sailfishos-open | no Android 11 vndservicemanager, gbinder API 28, no keymaster wait |
| halium-android-rootfs 9.0 | UBports Halium 9 GSI | packaged like the Halium 11 one |
| droid-config-halium-tbx606f | this repo, `device/` | device config, patterns |

Not included yet: camera and hardware video (`gstreamer1.0-droid` needs a newer
droidmedia than the Halium 9 image has), Waydroid.
