# Sailfish OS for TB-X606F: Phase 0 findings (2026-11-29)

> Historical. Superseded by [README.md](README.md): route C worked, and the
> camera did not need an Android rebuild (gst-droid 0.20251025.0 against the
> image's droidmedia API, see README).

## 1. Kernel config: PASS (config resolves; not compiled yet)
- `mer_verify_kernel_config` (mer-hybris/mer-kernel-check e6b5764) against the UT
  kernel config (`tab_m10_ubuntu_touch/kernel/config-built`) gave 6 errors, all
  netfilter/L2TP: IP_NF_MATCH_RPFILTER, NF_LOG_IPV4/IPV6, L2TP_IP, L2TP_V3.
- `kernel/sfos.fragment` fixes them, plus LOG target, CGROUP_DEVICE and FANOTIFY.
  Applied with olddefconfig on the real tree: all lines honoured, **0 errors**
  (`scripts/phase0-kernel-verify.sh`, result in `kernel/config-sfos-preview`).
- `CONFIG_ANDROID_PARANOID_NETWORK` is not flagged by the checker.
- The remaining warnings are optional (NFS, CIFS, BTRFS, MEMCG and similar).

## 2. Build host: PASS
- Platform SDK chroot (official tarball from releases.sailfishos.org) runs in WSL
  Debian at `~/sfos/sdks/sfossdk` (`scripts/phase0-sdk.sh`).
- Tooling `SailfishOS-latest` and target `SailfishOS-latest-aarch64` are
  **Sailfish OS 5.1.0.11 (Pispala)**.
- sb2 compiles an aarch64 binary and runs it under qemu (`scripts/phase0-sb2-test.sh`).
  Inside sb2, `/tmp` is per target, so builds have to work under `$HOME`.
- Disk: C: has 111 GB free (WSL's own 915 GB figure is virtual).

## 3. Android base: three candidates
| Route | What | Evidence | Cost |
|---|---|---|---|
| **C: Sailfish on Halium (LXC)** | Same Halium 9 system image, LXC container and halium-overlay as our Ubuntu Touch port. Uses the `droid-config-halium` pattern. | Repos exist for Volla mimameid/algiz, Fxtec Pro1, furiphone and pdx225, **all on Halium 11 to 14; no Halium 9 instance found**. OBS `nemo:devel:hw:halium:11` has 19 packages (libhybris 0.0.5.58, droid-config-halium, pulseaudio-modules-droid(-hidl), qt5-qpa-hwcomposer-plugin…). No boot/initrd package: the kernel-adaptation package builds boot.img and initrd. | We rebuild those ~19 packages for Android 9 in sb2 (headers from a sparse halium-9.0 tree). **droidmedia does not match**: gst-droid master needs `droidmedia >= 0.20260902.0`, but the image's libdroidmedia is from 2019–2020. Camera and hardware video therefore need droidmedia rebuilt in a halium-9.0 tree (partial sync, `mka droidmedia`), or an older gst-droid. Neither is needed for the UI to boot. |
| **A: classic hybris-16.0** | Our own minimal device tree on the pattern of Volla yggdrasil (MT6763, Android 9). | Seen: HelloVolla/local_manifests hybris-16.0; CI on GitLab. | 60 to 100 GB Android sync and build on a 111 GB disk; new device tree; the Android services needs fresh overrides (no LXC). |
| B: droid-system packaging | `mer-hybris/droid-system-device` packages a system tree as an RPM. | Seen (Sony). | Building block, not a full route. |

### Decision: route C, with route A as fallback
- It reuses everything Ubuntu Touch already proved on this tablet: the GSI, LXC,
  the `mount-android-partitions` patch, the halium-overlay `.rc` overrides
  (microtrust, keymaster, pq, vndservicemanager) and the kernel. The boot image
  needs a Sailfish initrd (the UT initrd is UT-specific). Waydroid on Sailfish
  is unverified.
- Extra work: ~19 middleware packages built in sb2. A partial halium-9.0 sync
  (estimated 30 to 50 GB, unmeasured) only becomes necessary for camera and video.
- Kill criterion: if libhybris built against Halium 9 headers can't render
  (EGL test on the tablet), switch to route A.

## Phase 1 start (proposed)
1. Android headers for Halium 9 (libhybris `extract-headers.sh` on a sparse
   halium-9.0 checkout: bionic, system/core, hardware/libhardware, frameworks/native…).
2. Build libhybris in sb2 against those headers.
3. Package the kernel (UT kernel + sfos.fragment) with kernel-adaptation-simplified.
4. droid-config-halium-tbx606f, using the Volla mimameid repo as the template.
5. mic image. **Install target still needs the user's choice:** dual-boot
   (boot image in `recovery`, rootfs on microSD, UT untouched) or replace UT.
