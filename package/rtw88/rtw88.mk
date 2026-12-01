################################################################################
#
# rtw88
#
################################################################################

# lwfinger's backport of the mainline driver, which builds against kernels
# older than the 6.5 that first carried rtw88's SDIO support in tree. Locked
# to a commit: upstream master moves with mainline and is not tagged.
RTW88_VERSION = a56bcd26e770257612a0803249cbd4095fc6feca
RTW88_SITE = https://github.com/lwfinger/rtw88
RTW88_SITE_METHOD = git
RTW88_LICENSE = GPL-2.0 OR BSD-3-Clause
RTW88_INSTALL_STAGING = NO
RTW88_INSTALL_TARGET = YES

# Narrow the module list to the RTL8821CS set; see the header of Kbuild.
define RTW88_INSTALL_KBUILD
	$(INSTALL) -D -m 0644 $(RTW88_PKGDIR)/Kbuild $(@D)/Kbuild
endef
RTW88_POST_PATCH_HOOKS += RTW88_INSTALL_KBUILD

$(eval $(kernel-module))
$(eval $(generic-package))
