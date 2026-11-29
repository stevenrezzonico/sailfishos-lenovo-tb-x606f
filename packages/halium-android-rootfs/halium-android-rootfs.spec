# Halium 9 generic system image (the same one the TB-X606F Ubuntu Touch port
# uses), installed where the Halium initrd and droid-config-halium expect it.
# Mirrors halium-android-rootfs 11.0 on Sailfish OBS (nemo:devel:hw:halium:11).
# Source: halium_halium_arm64.tar.xz (UBports generic_arm64 CI), pinned by
# sha256 in the UT port's scripts/inputs.lock; extracted by
# scripts/prepare-halium-rootfs.sh into the build directory.
Name:       halium-android-rootfs
Summary:    Halium 9.0 Android system image for the LXC container
Version:    9.0
Release:    2
License:    Apache-2.0
URL:        https://github.com/Halium
BuildArch:  noarch
AutoReqProv: no
# The image's libdroidmedia.so implements the droidmedia 0.20260403.0 API
# (scripts/droidmedia-match.sh); gst-droid's runtime dependency points here,
# as with halium-android-rootfs 11.0 on OBS.
Provides:   droidmedia = 0.20260403.0
%define __os_install_post %{nil}

%description
%{summary}.

%prep

%build

%install
mkdir -p %{buildroot}/var/lib/lxc/android
cp --sparse=always android-rootfs.img %{buildroot}/var/lib/lxc/android/android-rootfs.img

%files
%dir /var/lib/lxc/android
/var/lib/lxc/android/android-rootfs.img
