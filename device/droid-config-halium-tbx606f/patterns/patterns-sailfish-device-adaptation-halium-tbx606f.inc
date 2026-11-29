%package -n patterns-sailfish-device-adaptation-halium-tbx606f
Summary: Sailfish HW Adaptation halium-tbx606f

Requires: droid-config-halium-tbx606f-sailfish
Requires: droid-config-halium-tbx606f-pulseaudio-settings
Requires: droid-config-halium-tbx606f-policy-settings
Requires: droid-config-halium-tbx606f-preinit-plugin
Requires: droid-config-halium-tbx606f-bluez5

Requires: qt5-plugin-generic-evdev

# Hybris packages (built for Halium 9 in this project)
Requires: libhybris >= 0.0.5.48
Requires: libhybris-libEGL
Requires: libhybris-libGLESv2
Requires: libhybris-libwayland-egl

# Halium (Android 9 system image in an LXC container)
Requires: lxc
Requires: halium-android-rootfs

# Bluetooth (Android HIDL BT HAL via bluebinder)
Requires: bluez5-tools
Requires: bluebinder

# No modem; netd stub keeps the Android side happy
Requires: dummy_netd

# Sensors (Android sensors HAL over binder)
Requires: hybris-libsensorfw-qt5-binder

# Audio: Android 9 audio HAL through pulseaudio-modules-droid (jb2q = Android <= 10)
Requires: pulseaudio-modules-droid-jb2q
Requires: audiosystem-passthrough-dummy-af

# Display and UI
Requires: qt5-qtwayland-wayland_egl
Requires: qt5-qpa-hwcomposer-plugin
Requires: qtscenegraph-adaptation

# GStreamer with camera and hardware codecs: gstreamer1.0-droid 0.20251025.0
# built here against droidmedia 0.20260403.0, the API level of the Halium 9
# image's libdroidmedia (Jolla's newer gst-droid needs the torch API it lacks).
Requires: gstreamer1.0-droid >= 0.20251025.0
Requires: gstreamer1.0
Requires: gstreamer1.0-plugins-good
Requires: gstreamer1.0-plugins-base
Requires: gstreamer1.0-plugins-bad
Requires: nemo-gstreamer1.0-interfaces

# Backlight / display power via hybris
Requires: mce-plugin-libhybris

# USB mode controller (developer mode = RNDIS + SSH for debugging)
Requires: usb-moded

Requires: rfkill

# MediaTek Wi-Fi hotspot support
Requires: sailfish-connman-plugin-tethering-wmtwifi

%description -n patterns-sailfish-device-adaptation-halium-tbx606f
Pattern with packages for halium-tbx606f HW Adaptation

%files -n patterns-sailfish-device-adaptation-halium-tbx606f
