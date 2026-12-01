################################################################################
#
# tslib
#
################################################################################

TSLIB_DRM_VERSION = 1.24
TSLIB_DRM_SITE = https://github.com/libts/tslib/releases/download/$(TSLIB_DRM_VERSION)
TSLIB_DRM_SOURCE = tslib-$(TSLIB_DRM_VERSION).tar.xz
TSLIB_DRM_LICENSE = GPL-2.0+ (programs), LGPL-2.1+ (libraries)
TSLIB_DRM_LICENSE_FILES = COPYING

TSLIB_DRM_INSTALL_STAGING = YES
TSLIB_DRM_INSTALL_STAGING_OPTS = DESTDIR=$(STAGING_DIR) LDFLAGS=-L$(STAGING_DIR)/usr/lib install

ifeq ($(BR2_TOOLCHAIN_HEADERS_AT_LEAST_3_6),)
TSLIB_DRM_CONF_OPTS += --disable-tools
endif

ifeq ($(BR2_STATIC_LIBS),y)
TSLIB_DRM_CONF_OPTS += \
	--enable-input=static \
	--enable-linear=static \
	--enable-median=static \
	--enable-pthres=static \
	--enable-iir=static \
	--enable-dejitter=static \
	--enable-debounce=static \
	--enable-skip=static \
	--enable-lowpass=static \
	--enable-invert=static \
	--enable-evthres=static \
	--enable-crop=static
endif

ifeq ($(BR2_PACKAGE_LIBDRM),y)
TSLIB_DRM_DEPENDENCIES += libdrm
TSLIB_DRM_CONF_OPTS += --with-drm
else
TSLIB_DRM_CONF_OPTS += --without-drm
endif

TSLIB_DRM_AUTORECONF = YES

$(eval $(autotools-package))
