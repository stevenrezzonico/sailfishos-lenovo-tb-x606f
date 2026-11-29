# Sailfish OS for the Lenovo Tab M10 (TB-X606F)

Community Sailfish OS 5.1 port, dual-booting next to the
[Ubuntu Touch port](https://github.com/stevenrezzonico/ubuntu-touch-lenovo-tb-x606f).
It runs on the same Halium 9 Android system image, kernel and vendor partition
as Ubuntu Touch ("Sailfish on Halium", like Volla's Halium ports), with the
hybris middleware rebuilt for Android 9. Phase 0 findings: [PHASE0.md](PHASE0.md).

**Status (2026-11-29, first day on the device):**

| Area | State |
|---|---|
| Display, UI, touch, volume keys | works (user-tested) |
| Audio with volume steps | works (user-tested) |
| Wi-Fi, DNS, browser | works (user-tested) |
| Bluetooth | controller up and scanning; pairing untested; address is MediaTek's NVRAM placeholder 00:00:46:00:00:01 |
| Accelerometer / auto-rotate, light sensor | sensors detected by sensorfwd; rotation not tested by hand |
| Camera | gst-droid captures from front and back camera (gst-launch); camera app no longer reports "no cameras", viewfinder not seen yet |
| Waydroid | Android boots with network (started over SSH); launcher icon not tried |
| MediaTek CPU deep idle | enabled at boot |
| Suspend, battery life | untested |

A fresh debug image built from this repo booted to the setup wizard with no
failed units (before the camera and Waydroid changes); later images passed
`scripts/check-image.sh` but were not boot-tested.

### Waydroid (Android apps)

Not in the image (it comes from the community Chum repository). On the tablet,
as root:

```
ssu ar sailfishos-chum https://repo.sailfishos.org/obs/sailfishos:/chum/5.1_aarch64/
ssu ur
zypper in waydroid waydroid-runner waydroid-sensors waydroid-settings waydroid-gbinder-config-hybris
waydroid init -i /userdata/system-data/var/lib/waydroid/images   # reuses Ubuntu Touch's images
# keep only the Sailfish launcher (waydroid-runner); waydroid.desktop is the
# generic Linux one (show-full-ui). Repeat after waydroid package updates.
sed -i '/^\[Desktop Entry\]/a NoDisplay=true' /usr/share/applications/waydroid.desktop
```

The device config already has what this tablet needs: the gbinder config for
the kernel's `anbox-*` binder devices and `tbx606-waydroid-fix` (Codec2 ashmem
pool, Android time zone; same fix as under Ubuntu Touch).

Fixes that made it work (all in the build):

| Symptom | Cause | Fix |
|---|---|---|
| Stuck at the Lenovo logo | `/dev/mtk_disp_mgr` root-only (Android `graphics` group absent) | `71-tbx606f-sailfish.rules` |
| UI crashes after ~1 s | Halium 9 HWC2 compat layer derefs a null client target | plugin patch + `QPA_HWC_NO_SLOT_CACHE=1` |
| No DNS | `ANDROID_PARANOID_NETWORK` blocks sockets outside Android's inet group | kernel: off |
| No user session on a fresh image | no memory cgroup: tmpfiles fails, boot-status wiped | kernel: `CONFIG_MEMCG` |
| Volume steps ignored | MTK HAL ignores `set_volume()` | `quirks=+no_hw_volume` |
| Bluetooth fails | no BT address (NVRAM placeholder), missing Android groups | `droid-get-bt-address.sh`, `droid-android-groups.service` |
| No auto-rotate | no hw-settings, sensors not declared | `hw-settings.ini` |
| Model "UNKNOWN" | no hw-release / SSU defaults | `droid-hal-version-halium-tbx606f`, `ssu-vendor-data-jolla` |
| Camera app does nothing | Jolla's gst-droid needs droidmedia ≥ 0.20260902 (torch API) | droidmedia-devel 0.20260403.0 + gst-droid 0.20251025.0 |
| Waydroid: Android never boots | Codec2 ION allocator crash on this kernel | `tbx606-waydroid-fix` (from the UT port) |

Debug access on dev installs: build with `DEBUG_SSH_PUBKEY=<key.pub>` and use
`tools/sf.sh` (root SSH over USB, 192.168.2.15). Release images have none.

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

Once: `scripts/phase0-sdk.sh` (Platform SDK + aarch64 target) and
`scripts/target-add-repos.sh` (hw:common repo, device-config build deps).
Then everything in one go:

```
scripts/build-everything.sh      # optional: DEBUG_SSH_PUBKEY=<key.pub> for a debug image
```

which runs, in order:

```
scripts/fetch-sources.sh         # upstream sources, pinned in sources.lock
scripts/prepare-halium-rootfs.sh # Halium 9 system image from the UT port's inputs
scripts/build-all.sh             # all packages, swapping the target to hybris EGL after libhybris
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
