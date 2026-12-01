include $(sort $(wildcard $(BR2_EXTERNAL_LEAFKVM_PATH)/package/*/*.mk))

ROOTFS_EROFS_ARGS += -L "$(ROOTFS_EXT2_LABEL)"
