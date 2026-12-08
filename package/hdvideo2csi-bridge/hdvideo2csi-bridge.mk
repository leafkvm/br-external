HDVIDEO2CSI_BRIDGE_SITE = https://github.com/leafkvm/hdvideo2csi-bridge
HDVIDEO2CSI_BRIDGE_SITE_METHOD = git
HDVIDEO2CSI_BRIDGE_VERSION = b564ad9c84f9e318d05c69b7ea84e31cac16a2e9
HDVIDEO2CSI_BRIDGE_LICENSE = GPL-3.0
HDVIDEO2CSI_BRIDGE_LICENSE_FILES = LICENSE
HDVIDEO2CSI_BRIDGE_INSTALL_STAGING = NO
HDVIDEO2CSI_BRIDGE_INSTALL_TARGET = YES
HDVIDEO2CSI_BRIDGE_DEPENDENCIES = dbus
HDVIDEO2CSI_BRIDGE_CARGO_BUILD_OPTS = --features dbus
HDVIDEO2CSI_BRIDGE_CARGO_INSTALL_OPTS = --features dbus
# Keep cargo artifacts in the package build dir even if a user-level cargo
# config (e.g. build.target-dir in ~/.cargo/config.toml) sets another one.
HDVIDEO2CSI_BRIDGE_CARGO_ENV = \
	CARGO_TARGET_DIR=$(@D)/target \
	CARGO_BUILD_BUILD_DIR=$(@D)/target

define HDVIDEO2CSI_BRIDGE_INSTALL_INIT_SYSTEMD
        $(INSTALL) -D -m 644 $(HDVIDEO2CSI_BRIDGE_PKGDIR)/hdvideo2csi-bridge.service \
                $(TARGET_DIR)/usr/lib/systemd/system/hdvideo2csi-bridge.service
        $(INSTALL) -D -m 644 $(HDVIDEO2CSI_BRIDGE_PKGDIR)/90-hdvideo2csi-bridge.rules \
                $(TARGET_DIR)/usr/lib/udev/rules.d/90-hdvideo2csi-bridge.rules
        $(INSTALL) -D -m 644 $(@D)/dbus/org.leafkvm.Bridge.conf \
                $(TARGET_DIR)/usr/share/dbus-1/system.d/org.leafkvm.Bridge.conf
endef

define HDVIDEO2CSI_BRIDGE_INSTALL_LICENSE
	$(INSTALL) -D -m 644 $(@D)/LICENSE \
		$(TARGET_DIR)/usr/share/licenses/hdvideo2csi-bridge/LICENSE
endef
HDVIDEO2CSI_BRIDGE_POST_INSTALL_TARGET_HOOKS += HDVIDEO2CSI_BRIDGE_INSTALL_LICENSE

$(eval $(cargo-package))
