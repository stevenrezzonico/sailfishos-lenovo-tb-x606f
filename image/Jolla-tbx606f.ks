# DisplayName: Sailfish OS for Lenovo Tab M10 TB-X606F (Halium 9) @ARCH@
# KickstartType: release
# SuggestedImageType: loop
# SuggestedArchitecture: aarch64
#
# Built by scripts/build-image.sh with mic in the Platform SDK.
# Template: HelloVolla/droid-config-halium-mimameid kickstart. Our own Halium 9
# packages come from the local mb2 output dir (@LOCALREPO@); everything else
# from Jolla's official release repositories and the community hw:common repo.

timezone --utc UTC

# Root filesystem image, booted from /userdata/sailfish/rootfs.img
part / --fstype="ext4" --size=8000 --label=sailfish

repo --name=tbx606f-halium9 --baseurl=file://@LOCALREPO@
repo --name=adaptation-community-common-@RELEASE@ --baseurl=https://repo.sailfishos.org/obs/nemo:/devel:/hw:/common/sailfish_latest_@ARCH@/
repo --name=adaptation-common-@RELEASE@ --baseurl=https://releases.jolla.com/releases/@RELEASE@/jolla-hw/adaptation-common/@ARCH@/
repo --name=apps-@RELEASE@ --baseurl=https://releases.jolla.com/jolla-apps/@RELEASE@/@ARCH@/
repo --name=hotfixes-@RELEASE@ --baseurl=https://releases.jolla.com/releases/@RELEASE@/hotfixes/@ARCH@/
repo --name=jolla-@RELEASE@ --baseurl=https://releases.jolla.com/releases/@RELEASE@/jolla/@ARCH@/

%packages
patterns-sailfish-device-configuration-halium-tbx606f
%end

%pre
export SSU_RELEASE_TYPE=release
touch $INSTALL_ROOT/.bootstrap
%end

%post
export SSU_RELEASE_TYPE=release
# Rebuild db using target's rpm
rm -f /var/lib/rpm/__db*
rpm --rebuilddb

# exit bootstrap mode
rm -f /.bootstrap

export LANG=en_US.UTF-8
export LC_COLLATE=en_US.UTF-8
export GSETTINGS_BACKEND=gconf

# run the oneshot triggers for root and first user uid
UID_MIN=$(grep "^UID_MIN" /etc/login.defs | tr -s " " | cut -d " " -f2)
DEVICEUSER=$(getent passwd $UID_MIN | sed 's/:.*//')
if [ -x /usr/bin/oneshot ]; then
   /usr/bin/oneshot --mic
   su -c "/usr/bin/oneshot --mic" $DEVICEUSER
fi

[ -n "@RELEASE@" ] && ssu release @RELEASE@
ssu mode 4

# Halium initrd: mount this rootfs read-write
touch /.writable_image
%end

%post --nochroot
if [ -n "$IMG_NAME" ]; then
    echo "BUILD: $IMG_NAME" >> $INSTALL_ROOT/etc/meego-release
fi
%end
