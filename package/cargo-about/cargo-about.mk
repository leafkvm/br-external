################################################################################
#
# cargo-about (host prebuilt binary for generating Rust third-party licenses)
#
################################################################################

CARGO_ABOUT_VERSION = 0.9.3
CARGO_ABOUT_HOST_ARCH = $(shell uname -m)
CARGO_ABOUT_SOURCE = cargo-about-$(CARGO_ABOUT_VERSION)-$(CARGO_ABOUT_HOST_ARCH)-unknown-linux-musl.tar.gz
CARGO_ABOUT_SITE = https://github.com/EmbarkStudios/cargo-about/releases/download/$(CARGO_ABOUT_VERSION)
CARGO_ABOUT_LICENSE = MIT OR Apache-2.0

define HOST_CARGO_ABOUT_INSTALL_CMDS
	$(INSTALL) -D -m 755 $(@D)/cargo-about $(HOST_DIR)/bin/cargo-about
endef

$(eval $(host-generic-package))
