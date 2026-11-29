# Device identity file /etc/hw-release for the TB-X606F Halium port.
# Same hw-release format as mer-hybris/droid-hal-version (droid-hal-version.inc),
# without its version bookkeeping of classic HADK packages (droid-bin,
# droid-hal-kernel, ...) that a Halium port does not have. ssu's board mapping
# (05-lenovo-halium-tbx606f.ini, [hwrelease.device]) and ssu-sysinfo read it.
%define rpm_device halium-tbx606f
Name:       droid-hal-version-%{rpm_device}
Summary:    Hardware adaptation version information for the Lenovo TB-X606F
Version:    5.1.0.11
Release:    1
License:    BSD
URL:        https://github.com/mer-hybris/droid-hal-version
BuildArch:  noarch
Provides:   droid-hal-version

%description
%{summary}.

%prep

%build

%install
mkdir -p %{buildroot}%{_prefix}/lib %{buildroot}%{_sysconfdir}
cat > %{buildroot}%{_prefix}/lib/hw-release <<EOF
# This file is copied as hw-release (analogous to os-release)
NAME="Lenovo Tab M10 (TB-X606F)"
ID=%{rpm_device}
MER_HA_DEVICE=%{rpm_device}
MER_HA_VENDOR=lenovo
VERSION="%{version}"
VERSION_ID=%{version}
PRETTY_NAME="Tab M10 (TB-X606F) %{version}"
SAILFISH_BUILD=%{release}
SAILFISH_FLAVOUR=release
HOME_URL="https://sailfishos.org/"
EOF
ln -s ..%{_prefix}/lib/hw-release %{buildroot}%{_sysconfdir}/hw-release

%files
%{_prefix}/lib/hw-release
%{_sysconfdir}/hw-release
