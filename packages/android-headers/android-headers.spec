# Android 9 (Halium 9.0) headers for building libhybris and other hybris
# middleware. Mirrors the Halium 11 android-headers package on Sailfish OBS
# (nemo:devel:hw:halium:11), which Provides droid-hal-devel.
Name:       android-headers
Summary:    Android 9 (Halium 9.0) header files for hybris middleware
Version:    9.0
Release:    2
License:    Apache-2.0
URL:        https://github.com/Halium/android-headers
BuildArch:  noarch
Provides:   droid-hal-devel
Requires:   /usr/bin/pkg-config

%description
%{summary}.

%prep

%build

%install
make install DESTDIR=%{buildroot} PREFIX=/usr PKGCONFIGDIR=%{_datadir}/pkgconfig
# Device identity for middleware builds (pulseaudio-modules-droid reads
# MER_HA_DEVICE from here); a classic HADK droid-hal-<device>-devel ships it.
mkdir -p %{buildroot}%{_includedir}/droid-devel
cat > %{buildroot}%{_includedir}/droid-devel/hw-release.vars <<'EOF'
MER_HA_DEVICE=halium-tbx606f
MER_HA_VENDOR=lenovo
MER_HA_VERSION_MAJOR=9
EOF

%files
%{_includedir}/android
%{_includedir}/droid-devel
%{_datadir}/pkgconfig/android-headers.pc
