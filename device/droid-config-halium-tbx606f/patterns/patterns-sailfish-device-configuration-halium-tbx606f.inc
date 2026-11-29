%package -n patterns-sailfish-device-configuration-halium-tbx606f
Summary: Sailfish HW Adaptation halium-tbx606f

Requires: patterns-sailfish-device-configuration-common-halium-tbx606f
Requires: patterns-sailfish-device-adaptation-halium-tbx606f

Requires: patterns-sailfish-applications
Requires: patterns-sailfish-ui

# Jolla Store (store-client) + Jolla account, default Store apps. Same as
# Volla's community ports; none of the license-restricted components
# (Android App Support, XT9, EAS, Maps) are part of these patterns.
Requires: patterns-sailfish-store-applications
Requires: patterns-sailfish-consumer-generic

# Device identity (/etc/hw-release) and SSU defaults: without them ssu-sysinfo
# reports "hw-release data not found" / "ssu config version 0" and Settings ->
# WLAN listed no networks although connman had them.
Requires: droid-hal-version-halium-tbx606f
Requires: ssu-vendor-data-jolla

# jolla-rnd-device enables usb-moded even before the UI is up (development)
Requires: jolla-rnd-device

Requires: sailfish-content-graphics-z1.25

# Mozilla location services (online); no GPS on this tablet
Requires: geoclue-provider-mlsdb

# Hardware test tool
Requires: csd

# 3 GB RAM: media booster improves app start-up
Requires: mapplauncherd-booster-silica-qt5-media

# WLAN suspend handling
Requires: sailfish-connman-plugin-suspend

# Porter / debug tools
Recommends: jolla-developer-mode
Recommends: busybox-static
Recommends: net-tools
Recommends: openssh-clients
Recommends: openssh-server
Recommends: vim-enhanced
Recommends: zypper
Recommends: strace
Recommends: mce-tools

%description -n patterns-sailfish-device-configuration-halium-tbx606f
Pattern with packages for halium-tbx606f configurations

%files -n patterns-sailfish-device-configuration-halium-tbx606f
