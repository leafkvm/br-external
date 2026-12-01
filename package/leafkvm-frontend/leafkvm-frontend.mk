LEAFKVM_FRONTEND_SITE = https://github.com/leafkvm/controller
LEAFKVM_FRONTEND_SITE_METHOD = git
LEAFKVM_FRONTEND_VERSION = 7bf8888188faa6bb50f008f1a80f05b133338300
LEAFKVM_FRONTEND_LICENSE = GPL-2.0-only
LEAFKVM_FRONTEND_LICENSE_FILES = ui/LICENSE
LEAFKVM_FRONTEND_INSTALL_TARGET = YES
LEAFKVM_FRONTEND_DEPENDENCIES = host-nodejs

NPM_CMD = env PATH=$(HOST_DIR)/bin:$$PATH $(HOST_DIR)/bin/node $(HOST_DIR)/bin/npm

ifeq ($(BR2_LEAFKVM_ONBOARD_STORAGE_EMULATION),y)
LEAFKVM_FRONTEND_BUILD_ENV = ONBOARD_STORAGE_EMULATION=true
endif

define LEAFKVM_FRONTEND_BUILD_CMDS
	cd $(@D)/ui && \
		$(NPM_CMD) install --unsafe-perm --no-audit --no-fund
	# Built files will be located in $(@D)/static directory (not in the ui directory, it's the parent)
	cd $(@D)/ui && $(LEAFKVM_FRONTEND_BUILD_ENV) $(NPM_CMD) run build:device
	$(HOST_DIR)/bin/node $(LEAFKVM_FRONTEND_PKGDIR)/precompress.cjs $(@D)/static
endef

define LEAFKVM_FRONTEND_INSTALL_TARGET_CMDS
	# Remove old originals and obsolete hashes from incremental builds.
	rm -rf $(TARGET_DIR)/usr/share/leafkvm-frontend
	$(INSTALL) -d $(TARGET_DIR)/usr/share/leafkvm-frontend
	cp -a $(@D)/static/* $(TARGET_DIR)/usr/share/leafkvm-frontend/
	$(INSTALL) -D -m 644 $(@D)/ui/LICENSE \
		$(TARGET_DIR)/usr/share/licenses/leafkvm/LICENSE-ui
endef

$(eval $(generic-package))
