LEAFKVM_RS_SITE = https://github.com/leafkvm/controller
LEAFKVM_RS_SITE_METHOD = git
LEAFKVM_RS_VERSION = 7bf8888188faa6bb50f008f1a80f05b133338300
LEAFKVM_RS_LICENSE = AGPL-3.0-only, GPL-3.0-only (slint-drm)
LEAFKVM_RS_LICENSE_FILES = LICENSE crates/slint-drm/LICENSE
LEAFKVM_RS_INSTALL_STAGING = NO
LEAFKVM_RS_INSTALL_TARGET = YES
LEAFKVM_RS_DEPENDENCIES = rockchip-kmpp rockchip-rga librkcrypto alsa-lib libdrm libevdev systemd dbus host-protobuf host-cargo-about

# Pin cargo's target and build dirs to the package build dir so that a
# user-level cargo config (e.g. build.target-dir in ~/.cargo/config.toml,
# which cargo finds by walking up from the build dir) cannot redirect the
# artifacts that the install commands below expect in $(@D)/target.
LEAFKVM_RS_CARGO_TARGET_ENV = \
	CARGO_TARGET_DIR=$(@D)/target \
	CARGO_BUILD_BUILD_DIR=$(@D)/target

LEAFKVM_RS_CARGO_ENV = \
	$(LEAFKVM_RS_CARGO_TARGET_ENV) \
	BINDGEN_EXTRA_CLANG_ARGS="--sysroot=$(STAGING_DIR) --gcc-install-dir=$(firstword $(wildcard $(HOST_DIR)/opt/ext-toolchain/lib/gcc/*/*))"

ifeq ($(BR2_LEAFKVM_ONBOARD_STORAGE_EMULATION),y)
LEAFKVM_RS_CARGO_BUILD_OPTS += \
	--features leafkvm-server/onboard_storage_emulation,leafkvm-gui/onboard_storage_emulation
endif

define LEAFKVM_RS_INSTALL_INIT_SYSTEMD
        # Remove obsolete units and enablement links on incremental builds.
        rm -f $(TARGET_DIR)/usr/lib/systemd/system/emergency-gui.service \
                $(TARGET_DIR)/usr/lib/systemd/system/factory-reset-gui.service \
                $(TARGET_DIR)/etc/systemd/system/emergency.target.wants/emergency-gui.service \
                $(TARGET_DIR)/etc/systemd/system/multi-user.target.wants/leafkvm-gui.service
        $(INSTALL) -D -m 644 $(LEAFKVM_RS_PKGDIR)/leafkvm-server.service \
                $(TARGET_DIR)/usr/lib/systemd/system/leafkvm-server.service
        $(INSTALL) -D -m 644 $(LEAFKVM_RS_PKGDIR)/leafkvm-gui.service \
                $(TARGET_DIR)/usr/lib/systemd/system/leafkvm-gui.service
endef

define LEAFKVM_RS_INSTALL_TARGET_CMDS
        $(INSTALL) -D -m 755 $(@D)/target/*/release/leafkvm-server \
                $(TARGET_DIR)/usr/bin/leafkvm-server
        $(INSTALL) -D -m 755 $(@D)/target/*/release/leafkvm-gui \
                $(TARGET_DIR)/usr/bin/leafkvm-gui
        $(INSTALL) -D -m 644 $(@D)/LICENSE \
                $(TARGET_DIR)/usr/share/licenses/leafkvm/LICENSE-controller
        $(INSTALL) -D -m 644 $(@D)/crates/slint-drm/LICENSE \
                $(TARGET_DIR)/usr/share/licenses/leafkvm/LICENSE-slint-drm
        cd $(@D) && $(TARGET_MAKE_ENV) $(PKG_CARGO_ENV) \
                $(LEAFKVM_RS_CARGO_TARGET_ENV) \
                CARGO=$(HOST_DIR)/bin/cargo \
                $(HOST_DIR)/bin/cargo-about generate $(LEAFKVM_RS_PKGDIR)/about.hbs \
                -c $(LEAFKVM_RS_PKGDIR)/about.toml --offline -o $(@D)/THIRD_PARTY_LICENSES-rust.txt
        $(INSTALL) -D -m 644 $(@D)/THIRD_PARTY_LICENSES-rust.txt \
                $(TARGET_DIR)/usr/share/licenses/leafkvm/THIRD_PARTY_LICENSES-rust.txt
endef

$(eval $(cargo-package))
