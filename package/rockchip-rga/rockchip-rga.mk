################################################################################
#
# rockchip-rga
#
################################################################################

ROCKCHIP_RGA_VERSION = 01b8ba082ea3cfb4c7b2dc8b1337da308b1a166c
ROCKCHIP_RGA_SITE = https://github.com/rockchip-toybrick/hardware_rockchip_librga
ROCKCHIP_RGA_SITE_METHOD = git
ROCKCHIP_RGA_LICENSE = Apache-2.0
ROCKCHIP_RGA_LICENSE_FILES = COPYING
ROCKCHIP_RGA_INSTALL_STAGING = YES

ROCKCHIP_RGA_CONF_OPTS = -Dlibrga_demo=false

$(eval $(meson-package))
