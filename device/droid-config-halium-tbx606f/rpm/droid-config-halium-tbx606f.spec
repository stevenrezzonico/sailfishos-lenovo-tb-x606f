# Sailfish OS device configuration for the Lenovo Tab M10 (TB-X606F,
# MediaTek MT6765), Halium 9 based.
# Template: HelloVolla/droid-config-halium-mimameid. Macros are documented in
# droid-configs-device/droid-configs.inc (mer-hybris/droid-hal-configs).

%define device halium-tbx606f
%define vendor lenovo

%define vendor_pretty Lenovo
%define device_pretty Tab M10 (TB-X606F)

# Community HW adaptations need this
%define community_adaptation 1

# Wi-Fi only tablet
%define remove_modem 1
# Needed even without a modem: droid-configs.inc emits an empty shell `if`
# block (a syntax error) when no ofono macros are set. Same values as Volla.
%define ofono_enable_plugins bluez5,hfp_ag_bluez5
%define ofono_disable_plugins bluez4,dun_gw_bluez4,hfp_ag_bluez4,hfp_bluez4,dun_gw_bluez5,hfp_bluez5

%define disable_tools 1

# 10.1" 1200x1920. The HADK formula (4.5/diag * width/540) gives 1.0, which is
# tiny on a tablet held at arm's length; 1.25 matches other community tablets.
%define pixel_ratio 1.25

Requires: droid-config-halium
AutoReqProv: no

Provides: droid-hal
Provides: droid-hal-tools
# droid-configs-device's common sparse ships /etc/ofono/binder.conf, which
# Jolla's ofono-configs-binder also owns (same as Volla's config)
Provides: ofono-configs-binder
Provides: ofono-configs

%include droid-configs-device/droid-configs.inc
%include patterns/patterns-sailfish-device-adaptation-halium-tbx606f.inc
%include patterns/patterns-sailfish-device-configuration-halium-tbx606f.inc

# IMPORTANT if you want to comment out any macros in your .spec, delete the %
# sign, otherwise they will remain defined!
